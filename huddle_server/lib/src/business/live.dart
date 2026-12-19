import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'matching.dart';
import 'seed.dart';

/// Channel names. Women-only parties use their own board channel, so nobody
/// else's phone even learns that they exist.
String placeChannel(int placeId, {required bool womenOnly}) =>
    womenOnly ? 'place-$placeId-women' : 'place-$placeId';
String partyChannel(int partyId) => 'party-$partyId';

/// Tells every phone that needs it about a change that is already saved.
Future<void> broadcast(
  Session session,
  Party party,
  PartyEventType type, {
  int? memberId,
  String? message,
  bool board = false,
  String? boardMessage,
}) async {
  await session.messages.postMessage(
    partyChannel(party.id!),
    PartyEvent(
      type: type,
      partyId: party.id!,
      memberId: memberId,
      message: message,
    ),
  );
  if (board) {
    await broadcastBoard(session, party, type, message: boardMessage);
  }
}

/// Sends an event only to the pickup point's board channel (and for normal
/// pickups, to every nearby normal pickup within [boardNearbyM]). Groups stay
/// separate.
Future<void> broadcastBoard(
  Session session,
  Party party,
  PartyEventType type, {
  String? message,
}) async {
  final event = PartyEvent(type: type, partyId: party.id!, message: message);
  final origin = party.place ?? await Place.db.findById(session, party.placeId);
  if (origin == null || origin.group) {
    await session.messages.postMessage(
      placeChannel(party.placeId, womenOnly: party.womenOnly),
      event,
    );
    return;
  }
  final box = boundingBox(origin.lat, origin.lng, boardNearbyM);
  final candidates = await Place.db.find(
    session,
    where: (t) =>
        t.group.equals(false) &
        t.name.notLike('%$retiredMark%') &
        t.lat.between(box.minLat, box.maxLat) &
        t.lng.between(box.minLng, box.maxLng),
  );
  final targets = <int>{party.placeId};
  for (final p in candidates) {
    if (haversineM(origin.lat, origin.lng, p.lat, p.lng) <= boardNearbyM) {
      targets.add(p.id!);
    }
  }
  for (final id in targets) {
    await session.messages.postMessage(
      placeChannel(id, womenOnly: party.womenOnly),
      event,
    );
  }
}
