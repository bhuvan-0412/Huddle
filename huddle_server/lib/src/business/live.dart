import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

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

/// Sends an event only to the pickup point's board channel (not the party's
/// own member channel).
Future<void> broadcastBoard(
  Session session,
  Party party,
  PartyEventType type, {
  String? message,
}) => session.messages.postMessage(
  placeChannel(party.placeId, womenOnly: party.womenOnly),
  PartyEvent(type: type, partyId: party.id!, message: message),
);
