import 'package:async/async.dart';
import 'package:serverpod/serverpod.dart';

import '../business/access.dart';
import '../business/errors.dart';
import '../business/groups.dart';
import '../business/live.dart';
import '../business/matching.dart';
import '../business/party_rules.dart';
import '../generated/protocol.dart';

/// Live updates. Events say what changed; the app then reloads the state it is
/// allowed to see. Both streams open with a `connected` event, so a phone that
/// reconnects always catches up.
class LiveEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Who has each board open, by place and then profile. Only the count is ever
  /// sent. Held in memory, so it covers one server.
  static final _watching = <int, Map<int, int>>{};

  /// The board at a pickup point, with how many people are looking at it.
  /// [riding] is the gender of the person the caller is booking for, if any.
  Stream<PartyEvent> place(
    Session session,
    int placeId, {
    Gender? riding,
  }) async* {
    final me = await requireProfile(session);
    final spot = await Place.db.findById(session, placeId);
    if (spot == null) {
      fail("That code doesn't open anything. Ask for a new one.");
    }
    if (spot.group) {
      await requireGroupAccess(session, spot, me);
    }
    final events = StreamGroup.merge([
      session.messages.createStream<PartyEvent>(
        placeChannel(placeId, womenOnly: false),
      ),
      if (mayUseWomenOnly(me, riding: riding))
        session.messages.createStream<PartyEvent>(
          placeChannel(placeId, womenOnly: true),
        ),
    ]);
    final watching = _watching.putIfAbsent(placeId, () => {});
    watching.update(me.id!, (n) => n + 1, ifAbsent: () => 1);
    final central = session.serverpod.server.messageCentral;
    void announce() => central.postMessage(
      placeChannel(placeId, womenOnly: false),
      PartyEvent(
        type: PartyEventType.presence,
        partyId: 0,
        message: '${watching.length}',
      ),
    );
    try {
      yield PartyEvent(type: PartyEventType.connected, partyId: 0);
      announce();
      yield* events;
    } finally {
      final left = watching[me.id!]! - 1;
      left == 0 ? watching.remove(me.id!) : watching[me.id!] = left;
      announce();
    }
  }

  /// One party's events, for its members and people waiting for approval.
  Stream<PartyEvent> party(Session session, int partyId) async* {
    const allowed = {MemberStatus.requested, ...seated};
    final me = await requireProfile(session);
    final partyRow = await Party.db.findById(session, partyId);
    if (partyRow == null ||
        (partyRow.womenOnly && me.gender != Gender.female)) {
      fail('This party is no longer available.');
    }
    final events = session.messages.createStream<PartyEvent>(
      partyChannel(partyId),
    );
    final member = await requireMember(session, partyId, me, status: allowed);
    yield PartyEvent(type: PartyEventType.connected, partyId: partyId);
    await for (final event in events) {
      yield event;
      // Stop listening once this person is no longer part of the party.
      final now = await PartyMember.db.findById(session, member.id!);
      if (now == null || !allowed.contains(now.status)) return;
    }
  }
}
