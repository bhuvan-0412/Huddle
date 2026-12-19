import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'access.dart';
import 'errors.dart';
import 'groups.dart';
import 'history.dart';
import 'matching.dart';
import 'party_rules.dart';
import 'seed.dart';

/// Privacy layer: the only place server rows become something a phone receives.

MyProfile myProfileView(Profile p) => MyProfile(
  phone: p.phone,
  displayName: p.displayName,
  username: p.username,
  showUsername: p.showUsername,
  gender: p.gender,
  language: p.language,
  emergencyContact: p.emergencyContact,
  verifiedEmail: p.verifiedEmail,
  emailVerifiedAt: p.emailVerifiedAt,
  womenOnlyPaused: p.womenOnlyPausedAt != null,
  complete: p.completedAt != null,
);

PublicMember _publicMember(
  PartyMember m,
  Party party,
  Profile viewer,
  Map<int, History> histories,
) => PublicMember(
  id: m.id!,
  shownName: m.seatName(m.profile!),
  bookedBy: m.riderName == null ? null : m.profile!.shownName,
  status: m.status,
  etaAt: m.etaAt,
  isLeader: m.profileId == party.leaderId,
  isMe: m.profileId == viewer.id,
  isPayer: m.profileId == payerOf(party),
  rides: histories[m.profileId]?.rides ?? 0,
  noShows: histories[m.profileId]?.noShows ?? 0,
  unpaidRides: histories[m.profileId]?.unpaid ?? 0,
  unpaidHere: m.unpaid,
  practice: m.profile!.practice,
  // The badge belongs to whoever booked, not to the person in the seat.
  emailVerified: m.riderName == null && m.profile!.verifiedEmail != null,
);

PartyView _partyView(
  Party party,
  List<PartyMember> seatedMembers, {
  required bool exactDrop,
  int? pickupDistanceM,
}) {
  final leader = seatedMembers
      .where((m) => m.profileId == party.leaderId)
      .firstOrNull;
  return PartyView(
    id: party.id!,
    place: party.place!,
    dropLabel: exactDrop ? dropName(party) : '${party.area!.locality} area',
    area: exactDrop ? party.area : null,
    dropLat: exactDrop ? party.dropLat : null,
    dropLng: exactDrop ? party.dropLng : null,
    vehicle: party.vehicle,
    seats: party.seats,
    seatsTaken: seatedMembers.length,
    joinMode: party.joinMode,
    womenOnly: party.womenOnly,
    leavesAt: party.leavesAt,
    status: party.status,
    openAtMeet: party.openAtMeet,
    practice: party.practice,
    leaderName: leader?.seatName(leader.profile!) ?? '',
    leaderEmailVerified:
        leader?.riderName == null && leader?.profile!.verifiedEmail != null,
    quotedFare: party.quotedFare,
    pickupDistanceM: pickupDistanceM,
  );
}

/// The drop's name for people who may know it exactly.
String dropName(Party party) {
  final area = party.area!;
  final away = haversineM(party.dropLat, party.dropLng, area.lat, area.lng);
  return away < 75 ? area.name : '${area.name} area';
}

/// Parties still forming at a pickup point (or nearby normal pickups within
/// [boardNearbyM]) that [viewer] is allowed to see. Groups stay separate.
/// Women-only parties and parties with a blocked person in them are left out.
Future<List<({Party party, PartyView view})>> visibleParties(
  Session session,
  int placeId,
  Profile viewer, {
  Gender? riding,
}) async {
  final origin = await Place.db.findById(session, placeId);
  if (origin == null) return [];
  if (origin.group) {
    await requireGroupAccess(session, origin, viewer);
    if (isGroupClosed(origin)) return [];
  }
  final distances = <int, int>{placeId: 0};
  if (!origin.group) {
    final box = boundingBox(origin.lat, origin.lng, boardNearbyM);
    final nearby = await Place.db.find(
      session,
      where: (t) =>
          t.group.equals(false) &
          t.name.notLike('%$retiredMark%') &
          t.lat.between(box.minLat, box.maxLat) &
          t.lng.between(box.minLng, box.maxLng),
    );
    for (final p in nearby) {
      final d = haversineM(origin.lat, origin.lng, p.lat, p.lng);
      if (d <= boardNearbyM) {
        distances[p.id!] = p.id == placeId ? 0 : (d / 10).round() * 10;
      }
    }
  }
  final since = DateTime.now().toUtc().subtract(const Duration(minutes: 5));
  final parties = await Party.db.find(
    session,
    where: (t) =>
        t.placeId.inSet(distances.keys.toSet()) &
        (t.status.inSet(formingParty) |
            (t.status.equals(PartyStatus.going) & t.openAtMeet.equals(true))) &
        t.practice.equals(false) &
        (t.leavesAt > since),
    orderByList: (t) => [t.leavesAt, t.id],
    include: Party.include(place: Place.include(), area: Area.include()),
  );
  if (parties.isEmpty) return [];
  final members = await PartyMember.db.find(
    session,
    where: (t) =>
        t.partyId.inSet({for (final p in parties) p.id!}) &
        t.status.inSet(seated),
    include: PartyMember.include(profile: Profile.include()),
  );
  final blocked = await blockedWith(session, viewer.id!);
  final result = <({Party party, PartyView view})>[];
  for (final party in parties) {
    if (party.womenOnly && !mayUseWomenOnly(viewer, riding: riding)) continue;
    final inside = [
      for (final m in members)
        if (m.partyId == party.id) m,
    ];
    if (inside.any((m) => blocked.contains(m.profileId))) continue;
    final exactDrop =
        party.showExactDrop || inside.any((m) => m.profileId == viewer.id);
    final dist = distances[party.placeId];
    result.add((
      party: party,
      view: _partyView(
        party,
        inside,
        exactDrop: exactDrop,
        pickupDistanceM: (dist == null || dist == 0) ? null : dist,
      ),
    ));
  }
  return result;
}

Future<PartyDetail> partyDetail(
  Session session,
  int partyId,
  Profile viewer,
) async {
  final mine = await requireMember(
    session,
    partyId,
    viewer,
    status: {MemberStatus.requested, ...seated},
  );
  final party = (await Party.db.findById(
    session,
    partyId,
    include: Party.include(place: Place.include(), area: Area.include()),
  ))!;
  if (party.womenOnly && viewer.gender != Gender.female) {
    fail('This party is no longer available.');
  }
  final members = await membersOf(session, partyId);
  final isLeader = party.leaderId == viewer.id;
  final isIn = mine.status != MemberStatus.requested;
  final requests = isLeader
      ? await membersOf(session, partyId, status: {MemberStatus.requested})
      : <PartyMember>[];
  final histories = await historiesOf(session, {
    viewer.id!,
    for (final m in [...members, ...requests]) m.profileId,
  });
  PublicMember view(PartyMember m) =>
      _publicMember(m, party, viewer, histories);
  return PartyDetail(
    party: _partyView(party, members, exactDrop: party.showExactDrop || isIn),
    me: view(mine.copyWith(profile: viewer)),
    members: [for (final m in members) view(m)],
    requests: [for (final m in requests) view(m)],
    colorIndex: isIn ? party.colorIndex : null,
    flashPattern: isIn ? party.flashPattern : null,
    ridePlate: isIn ? party.ridePlate : null,
    share: equalShare(party.quotedFare, members.length),
  );
}
