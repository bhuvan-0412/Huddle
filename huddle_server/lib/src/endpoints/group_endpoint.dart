import 'package:serverpod/serverpod.dart';

import '../business/access.dart';
import '../business/errors.dart';
import '../business/groups.dart';
import '../business/history.dart';
import '../business/live.dart';
import '../business/matching.dart';
import '../business/party_rules.dart';
import '../business/views.dart';
import '../generated/protocol.dart';

/// Groups someone has opened, and how many people in them are going where.
class GroupEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// The caller's open groups, newest first.
  Future<List<Place>> mine(Session session) async {
    final me = await requireProfile(session);
    final access = await GroupAccess.db.find(
      session,
      where: (t) => t.profileId.equals(me.id!),
    );
    if (access.isEmpty) return [];
    return Place.db.find(
      session,
      where: (t) =>
          t.id.inSet({for (final a in access) a.placeId}) &
          t.group.equals(true) &
          (t.closesAt > DateTime.now().toUtc()),
      orderBy: (t) => t.createdAt.desc(),
      limit: 5,
    );
  }

  /// Counts the caller as going to the area nearest this point. The point
  /// itself is not kept.
  Future<void> setGoing(
    Session session,
    int placeId,
    double lat,
    double lng,
  ) async {
    final me = await requireProfile(session);
    final place = await _group(session, placeId, me);
    if (isGroupClosed(place)) fail('This group has ended.');
    double away(Area a) => haversineM(lat, lng, a.lat, a.lng);
    final areas = await Area.db.find(session);
    final area = areas.reduce((a, b) => away(a) <= away(b) ? a : b);
    if (away(area) > coverageM) fail('Huddle only covers Hyderabad for now.');
    final now = DateTime.now().toUtc();
    // Nobody needs yesterday's plans.
    await GroupGoing.db.deleteWhere(
      session,
      where: (t) => t.updatedAt < now.subtract(const Duration(days: 1)),
    );
    final row = GroupGoing(
      placeId: placeId,
      profileId: me.id!,
      areaId: area.id!,
      updatedAt: now,
    );
    final made = await GroupGoing.db.insert(session, [
      row,
    ], ignoreConflicts: true);
    if (made.isEmpty) {
      await GroupGoing.db.updateWhere(
        session,
        where: (t) => t.placeId.equals(placeId) & t.profileId.equals(me.id!),
        columnValues: (t) => [t.areaId(area.id!), t.updatedAt(now)],
      );
    }
    await _changed(session, placeId);
  }

  /// Stops counting the caller.
  Future<void> notGoing(Session session, int placeId) async {
    final me = await requireProfile(session);
    final gone = await GroupGoing.db.deleteWhere(
      session,
      where: (t) => t.placeId.equals(placeId) & t.profileId.equals(me.id!),
    );
    if (gone.isNotEmpty) await _changed(session, placeId);
  }

  /// Where the group is heading: the caller's own area first, then the busiest.
  Future<List<AreaGoing>> going(
    Session session,
    int placeId, {
    Gender? riding,
  }) async {
    final me = await requireProfile(session);
    final place = await _group(session, placeId, me);
    if (isGroupClosed(place)) return [];
    final waiting = await _waiting(session, placeId);
    final blocked = await blockedWith(session, me.id!);
    final people = <int, int>{};
    int? mine;
    for (final row in waiting) {
      if (blocked.contains(row.profileId)) continue;
      people.update(row.areaId, (n) => n + 1, ifAbsent: () => 1);
      if (row.profileId == me.id) mine = row.areaId;
    }
    final seats = <int, int>{};
    for (final (:party, :view) in await visibleParties(
      session,
      placeId,
      me,
      riding: riding,
    )) {
      final open = view.seats - view.seatsTaken;
      if (open <= 0) continue;
      seats.update(party.areaId, (n) => n + open, ifAbsent: () => open);
    }
    final areas = await Area.db.find(
      session,
      where: (t) => t.id.inSet({...people.keys, ...seats.keys}),
    );
    final rows = [
      for (final area in areas)
        AreaGoing(
          area: area,
          waiting: people[area.id] ?? 0,
          openSeats: seats[area.id] ?? 0,
          mine: area.id == mine,
        ),
    ];
    return rows..sort((a, b) {
      if (a.mine != b.mine) return a.mine ? -1 : 1;
      final busiest = b.waiting.compareTo(a.waiting);
      return busiest != 0 ? busiest : a.area.name.compareTo(b.area.name);
    });
  }

  /// Totals from the group's real shared rides. Practice rides don't count, and
  /// women-only ones are left out because the whole room can see this.
  Future<GroupImpact> impact(Session session, int placeId) async {
    final me = await requireProfile(session);
    await _group(session, placeId, me);
    final parties = await Party.db.find(
      session,
      where: (t) =>
          t.placeId.equals(placeId) &
          t.status.inSet({PartyStatus.riding, PartyStatus.done}) &
          t.startedAt.notEquals(null) &
          t.practice.equals(false) &
          t.womenOnly.equals(false),
    );
    final ids = {for (final p in parties) p.id!};
    final riders = ids.isEmpty
        ? <PartyMember>[]
        : await PartyMember.db.find(
            session,
            where: (t) => t.partyId.inSet(ids) & t.status.inSet(seated),
          );
    final answers = ids.isEmpty
        ? <RideFeedback>[]
        : await RideFeedback.db.find(
            session,
            where: (t) => t.partyId.inSet(ids),
          );
    var rides = 0, people = 0, saved = 0;
    for (final p in parties) {
      final n = riders.where((m) => m.partyId == p.id).length;
      if (n < 2) continue;
      rides++;
      people += n;
      saved += p.quotedFare * (n - 1);
    }
    return GroupImpact(
      rides: rides,
      people: people,
      saved: saved,
      answers: answers.length,
      again: answers.where((a) => a.again).length,
    );
  }

  Future<Place> _group(Session session, int placeId, Profile me) async {
    final place = await Place.db.findById(session, placeId);
    if (place == null || !place.group) {
      fail("That code doesn't open anything. Ask for a new one.");
    }
    await requireGroupAccess(session, place, me);
    return place;
  }

  /// People who chose an area recently and have not found a ride since.
  Future<List<GroupGoing>> _waiting(Session session, int placeId) async {
    final rows = await GroupGoing.db.find(
      session,
      where: (t) =>
          t.placeId.equals(placeId) &
          (t.updatedAt > DateTime.now().toUtc().subtract(goingFor)),
    );
    if (rows.isEmpty) return rows;
    final rides = await PartyMember.db.find(
      session,
      where: (t) =>
          t.profileId.inSet({for (final r in rows) r.profileId}) &
          t.status.inSet({
            MemberStatus.requested,
            MemberStatus.joined,
            MemberStatus.here,
            MemberStatus.reached,
          }),
    );
    return [
      for (final row in rows)
        if (!rides.any(
          (m) =>
              m.profileId == row.profileId &&
              (m.status != MemberStatus.reached ||
                  m.joinedAt.isAfter(row.updatedAt)),
        ))
          row,
    ];
  }

  Future<void> _changed(Session session, int placeId) =>
      session.messages.postMessage(
        placeChannel(placeId, womenOnly: false),
        PartyEvent(type: PartyEventType.waiting, partyId: 0),
      );
}
