import 'package:serverpod/serverpod.dart';

import '../business/access.dart';
import '../business/errors.dart';
import '../business/live.dart';
import '../business/matching.dart';
import '../business/party_rules.dart';
import '../business/views.dart';
import '../generated/protocol.dart';

/// The ride summary everyone gets together.
class RideEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// The caller's last 30 finished rides, newest first. Practice isn't kept.
  Future<List<PastRide>> past(Session session) async {
    final me = await requireProfile(session);
    final mine = {
      for (final m in await PartyMember.db.find(
        session,
        where: (t) => t.profileId.equals(me.id!) & t.status.inSet(seated),
      ))
        m.partyId: m,
    };
    if (mine.isEmpty) return [];
    final parties = await Party.db.find(
      session,
      where: (t) =>
          t.id.inSet(mine.keys.toSet()) &
          t.status.equals(PartyStatus.done) &
          t.startedAt.notEquals(null) &
          t.practice.equals(false),
      orderBy: (t) => t.doneAt.desc(),
      limit: 30,
      include: Party.include(place: Place.include(), area: Area.include()),
    );
    final riders = parties.isEmpty
        ? <PartyMember>[]
        : await PartyMember.db.find(
            session,
            where: (t) =>
                t.partyId.inSet({for (final p in parties) p.id!}) &
                t.status.inSet(seated),
          );
    return [
      for (final p in parties)
        if (riders.where((m) => m.partyId == p.id).length case final people
            when people >= 2)
          PastRide(
            partyId: p.id!,
            from: p.place!.name,
            to: dropName(p),
            endedAt: p.doneAt ?? p.leavesAt,
            people: people,
            share: equalShare(p.quotedFare, people),
            riderName: mine[p.id]!.riderName,
          ),
    ];
  }

  Future<RideSummary> summary(Session session, int partyId) async {
    final me = await requireProfile(session);
    await requireMember(session, partyId, me);
    final party = (await Party.db.findById(session, partyId))!;
    if (party.status != PartyStatus.done) {
      fail('The summary opens when the ride is finished.');
    }
    final people = (await membersOf(session, partyId)).length;
    final share = equalShare(party.quotedFare, people);
    final started = party.startedAt;
    final answer = await RideFeedback.db.findFirstRow(
      session,
      where: (t) => t.partyId.equals(partyId) & t.profileId.equals(me.id!),
    );
    return RideSummary(
      people: people,
      fare: party.quotedFare,
      share: share,
      savedEach: party.quotedFare - share,
      minutes: started == null
          ? null
          : party.doneAt?.difference(started).inMinutes,
      again: answer?.again,
    );
  }

  /// Saves whether the caller would use Huddle again. They can change it.
  Future<void> feedback(Session session, int partyId, bool again) async {
    final me = await requireProfile(session);
    await requireMember(session, partyId, me);
    final party = (await Party.db.findById(session, partyId))!;
    if (party.status != PartyStatus.done || party.practice) {
      fail('You can answer this after a shared ride.');
    }
    final made = await RideFeedback.db.insert(session, [
      RideFeedback(partyId: partyId, profileId: me.id!, again: again),
    ], ignoreConflicts: true);
    if (made.isEmpty) {
      await RideFeedback.db.updateWhere(
        session,
        where: (t) => t.partyId.equals(partyId) & t.profileId.equals(me.id!),
        columnValues: (t) => [t.again(again)],
      );
    }
    await broadcastBoard(session, party, PartyEventType.done);
  }
}
