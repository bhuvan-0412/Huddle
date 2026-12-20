import 'dart:io';
import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../business/access.dart';
import '../business/chat.dart';
import '../business/errors.dart';
import '../business/groups.dart';
import '../business/history.dart';
import '../business/live.dart';
import '../business/matching.dart';
import '../business/party_rules.dart';
import '../business/phrasebook.dart';
import '../business/practice.dart';
import '../business/seed.dart';
import '../business/views.dart';
import '../generated/protocol.dart';

/// Number of colours in the app's Go palette.
const goColorCount = 8;

/// Names matching the app's Go palette, used for big-board banners.
const goColorNames = [
  'red',
  'orange',
  'yellow',
  'green',
  'sky',
  'blue',
  'purple',
  'pink',
];

/// Short (`.`) and long (`-`) flashlight patterns, one chosen per party.
const goFlashPatterns = [
  '..-',
  '.-.',
  '-..',
  '---',
  '.--',
  '--.',
  '-.-',
  '....',
];

/// Posting, finding, joining and running parties.
///
/// Times arrive as minutes from now, so a phone with a wrong clock still works.
class PartyEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  DateTime _inMinutes(int minutes) =>
      DateTime.now().toUtc().add(Duration(minutes: minutes));

  void _checkEta(int minutes) {
    if (minutes < 0 || minutes > 120) {
      fail('Arrival must be within the next 2 hours.');
    }
  }

  Rider? _cleanRider(Rider? rider) {
    if (rider == null) return null;
    final name = rider.name.trim();
    if (name.isEmpty || name.length > 30) {
      fail("Enter the rider's name, up to 30 letters.");
    }
    return rider.copyWith(name: name);
  }

  String _tripToken() => const Uuid().v4();

  /// One pickup point. A group can only be read by its number after the caller
  /// has opened it with its random code.
  Future<Place> place(Session session, int placeId) async {
    final me = await requireProfile(session);
    final found =
        await Place.db.findById(session, placeId) ??
        fail("That code doesn't open anything. Ask for a new one.");
    if (found.group) await requireGroupAccess(session, found, me);
    return found;
  }

  /// Opens a group using its random code and records that the caller may read,
  /// join, and watch it.
  Future<Place> placeByCode(Session session, String code) async {
    final me = await requireProfile(session);
    final normalized = code.trim().toUpperCase();
    if (normalized.length < 8) {
      fail("That code doesn't open anything. Ask for a new one.");
    }
    final found = await Place.db.findFirstRow(
      session,
      where: (t) => t.code.equals(normalized) & t.group.equals(true),
    );
    if (found == null) {
      fail("That code doesn't open anything. Ask for a new one.");
    }
    await grantGroupAccess(session, found.id!, me.id!);
    return found;
  }

  /// Where other phones open the app, for a group's code. A server on a laptop
  /// calls itself "localhost", which means something else on every phone, so
  /// it gives its Wi-Fi address instead.
  Future<String> appAddress(Session session) async {
    final web = session.serverpod.config.webServer!;
    var host = web.publicHost;
    if (host == 'localhost') {
      final networks = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      );
      // Virtual adapters have addresses no phone can reach.
      final real = networks.where(
        (n) => !n.name.contains(RegExp('vEthernet|VMware|VirtualBox|WSL')),
      );
      host =
          real.expand((n) => n.addresses).map((a) => a.address).firstOrNull ??
          host;
    }
    return Uri(
      scheme: web.publicScheme,
      host: host,
      port: web.publicPort,
    ).toString();
  }

  /// The pickup point for any spot: one that is already within a short walk,
  /// so people near each other share a board, or a new one.
  Future<Place> pickupAt(Session session, double lat, double lng) async {
    await requireProfile(session);
    final box = boundingBox(lat, lng, pickupWalkM);
    Place? best;
    var away = pickupWalkM;
    for (final p in await Place.db.find(
      session,
      where: (t) =>
          t.group.equals(false) &
          t.name.notLike('%$retiredMark%') &
          t.lat.between(box.minLat, box.maxLat) &
          t.lng.between(box.minLng, box.maxLng),
    )) {
      final distance = haversineM(lat, lng, p.lat, p.lng);
      if (distance <= away) {
        best = p;
        away = distance;
      }
    }
    if (best != null) return best;
    final area = await _nearestArea(session, lat, lng);
    // Onto a 100 m grid, because the spot may be someone's home.
    double snap(double degrees) => (degrees * 1000).round() / 1000;
    for (var n = 1; n <= 50; n++) {
      final name = 'Near ${area.name}${n == 1 ? '' : ' ($n)'}';
      final existing = await Place.db.findFirstRow(
        session,
        where: (t) => t.group.equals(false) & t.name.equals(name),
      );
      if (existing != null) continue;
      return Place.db.insertRow(
        session,
        Place(name: name, lat: snap(lat), lng: snap(lng)),
      );
    }
    fail('Choose another pickup point.');
  }

  /// Opens a board for many people leaving together, such as a class of 50.
  /// They scan its code, then sort themselves into parties by destination.
  Future<Place> createGroup(
    Session session, {
    required String name,
    required double lat,
    required double lng,
  }) async {
    final me = await requireProfile(session);
    final title = name.trim();
    if (title.length < 3 || title.length > 40) {
      fail('Give the group a name of 3 to 40 letters.');
    }
    await _nearestArea(session, lat, lng);
    final now = DateTime.now().toUtc();
    final sameName = await Place.db.find(
      session,
      where: (t) => t.group.equals(true) & t.name.equals(title),
    );
    if (sameName.any((g) => !isGroupClosed(g, now: now))) {
      fail('That name is taken. Try adding the room or time.');
    }
    var code = generateGroupCode();
    while (await Place.db.count(session, where: (t) => t.code.equals(code)) >
        0) {
      code = generateGroupCode();
    }
    final created = await Place.db.insertRow(
      session,
      Place(
        name: title,
        lat: lat,
        lng: lng,
        group: true,
        code: code,
        createdAt: now,
        closesAt: now.add(groupOpenDuration),
      ),
    );
    await grantGroupAccess(session, created.id!, me.id!);
    return created;
  }

  Future<List<Area>> areas(Session session) =>
      Area.db.find(session, orderBy: (t) => t.id);

  /// Every party forming at a pickup point.
  /// [riding] is the gender of the person the caller is booking for, if any.
  Future<List<PartyView>> board(
    Session session,
    int placeId, {
    Gender? riding,
  }) async => [
    for (final p in await visibleParties(
      session,
      placeId,
      await requireProfile(session),
      riding: riding,
    ))
      p.view,
  ];

  /// How far from the drop to suggest travelling right now, in metres.
  Future<int> suggestedRadius(Session session) async =>
      suggestedRadiusM(DateTime.now());

  /// The landmark that names a drop point.
  Future<Area> _nearestArea(Session session, double lat, double lng) async {
    double away(Area a) => haversineM(lat, lng, a.lat, a.lng);
    final all = await areas(session);
    final nearest = all.reduce((a, b) => away(a) <= away(b) ? a : b);
    if (away(nearest) > coverageM) {
      fail('Huddle only covers Hyderabad for now.');
    }
    return nearest;
  }

  Future<PartyDetail> create(
    Session session, {
    required int placeId,
    required double dropLat,
    required double dropLng,
    required VehicleType vehicle,
    required JoinMode joinMode,
    required bool womenOnly,
    required bool showExactDrop,
    required int leavesInMinutes,
    required int etaMinutes,
    required int quotedFare,
    Rider? rider,
    bool? practice,
  }) async {
    final me = await requireProfile(session);
    final seat = _cleanRider(rider);
    final pretend = practice ?? false;
    _checkEta(etaMinutes);
    _checkFare(quotedFare);
    if (leavesInMinutes < 1 || leavesInMinutes > 120) {
      fail('Leave between 1 minute and 2 hours from now.');
    }
    if (etaMinutes > leavesInMinutes) {
      fail('You arrive after the party leaves. Pick a later leaving time.');
    }
    if (womenOnly) {
      if (me.womenOnlyPausedAt != null) {
        fail('Women-only is paused for you while we check a report.');
      }
      if (!mayUseWomenOnly(me, riding: seat?.gender)) {
        fail('Women-only parties are for women riders.');
      }
      if (seat != null) {
        fail('Only a woman riding herself can start a women-only party.');
      }
      if (pretend) fail("Practice rides can't be women only.");
    }
    final origin = await Place.db.findById(session, placeId);
    if (origin == null) fail('Choose another pickup point.');
    if (origin.group) {
      await requireGroupAccess(session, origin, me);
      if (isGroupClosed(origin)) fail('This group has ended.');
    }
    final area = await _nearestArea(session, dropLat, dropLng);
    final party = await session.db.transaction((tx) async {
      await requireFree(session, me, tx);
      if (origin.group) {
        await extendGroupClosing(session, origin, transaction: tx);
      }
      final party = await Party.db.insertRow(
        session,
        Party(
          leaderId: me.id!,
          placeId: placeId,
          areaId: area.id!,
          dropLat: dropLat,
          dropLng: dropLng,
          vehicle: vehicle,
          seats: seatsFor(vehicle),
          joinMode: joinMode,
          womenOnly: womenOnly,
          showExactDrop: showExactDrop,
          leavesAt: _inMinutes(leavesInMinutes),
          status: PartyStatus.open,
          quotedFare: quotedFare,
          practice: pretend,
        ),
        transaction: tx,
      );
      await PartyMember.db.insertRow(
        session,
        PartyMember(
          partyId: party.id!,
          profileId: me.id!,
          riderName: seat?.name,
          riderGender: seat?.gender,
          status: MemberStatus.joined,
          etaAt: _inMinutes(etaMinutes),
          tripToken: _tripToken(),
        ),
        transaction: tx,
      );
      return party;
    });
    // A practice ride never shows on anyone's board.
    await broadcast(session, party, PartyEventType.created, board: !pretend);
    if (pretend) await schedulePracticeJoin(session, party.id!);
    return partyDetail(session, party.id!, me);
  }

  /// Parties the caller could join, closest drop first, then leaving soonest.
  Future<List<PartyView>> search(
    Session session, {
    required int placeId,
    required double destLat,
    required double destLng,
    required int radiusM,
    required int etaMinutes,
    Gender? riding,
  }) async {
    final me = await requireProfile(session);
    final eta = _inMinutes(etaMinutes);
    final matches = <PartyView>[];
    final distances = <int, double>{};
    final visible = await visibleParties(session, placeId, me, riding: riding);
    for (final (:party, :view) in visible) {
      final distance = publicDistanceM(party, destLat, destLng);
      if (isJoinable(party) &&
          view.seatsTaken < party.seats &&
          !eta.isAfter(party.leavesAt) &&
          distance <= min(radiusM, maxRadiusM)) {
        distances[view.id] = distance;
        final way = publicWay(party, destLat, destLng);
        matches.add(
          view.copyWith(
            dropDistanceM: way.distanceM,
            dropBearing: way.bearing,
          ),
        );
      }
    }
    return matches..sort((a, b) {
      final byDrop = distances[a.id]!.compareTo(distances[b.id]!);
      return byDrop != 0 ? byDrop : a.leavesAt.compareTo(b.leavesAt);
    });
  }

  /// Joins at once, or asks the leader, depending on the party. The drop must
  /// be within [radiusM] of the caller's own destination, which is not stored.
  /// A seat booked for someone else in a women-only party always asks first.
  Future<PartyDetail> join(
    Session session,
    int partyId, {
    required int etaMinutes,
    required double destLat,
    required double destLng,
    required int radiusM,
    Rider? rider,
  }) async {
    final me = await requireProfile(session);
    final seat = _cleanRider(rider);
    _checkEta(etaMinutes);
    final (party, member) = await session.db.transaction((tx) async {
      await requireFree(session, me, tx);
      final party = await lockParty(session, partyId, tx);
      final origin = await Place.db.findById(
        session,
        party.placeId,
        transaction: tx,
      );
      if (origin != null && origin.group) {
        await requireGroupAccess(session, origin, me, transaction: tx);
        if (isGroupClosed(origin)) fail('This group has ended.');
      }
      final eta = _inMinutes(etaMinutes);
      // The same answer whether hidden or gone, so women-only and practice
      // parties stay unknown to everyone else.
      if (party.practice ||
          party.womenOnly && !mayUseWomenOnly(me, riding: seat?.gender)) {
        fail('This party is no longer available.');
      }
      if (party.status == PartyStatus.full) fail('This party just filled up.');
      if (!isJoinable(party)) {
        fail('This party is no longer available.');
      }
      if (eta.isAfter(party.leavesAt)) {
        fail('This party leaves before you arrive.');
      }
      final taken = await membersOf(session, partyId, transaction: tx);
      final blocked = await blockedWith(session, me.id!, transaction: tx);
      if (taken.any((m) => blocked.contains(m.profileId))) {
        fail('This party is no longer available.');
      }
      if (taken.length >= party.seats) fail('This party just filled up.');

      final instant =
          party.joinMode == JoinMode.instant &&
          !(party.womenOnly && seat != null);
      if (publicDistanceM(party, destLat, destLng) > min(radiusM, maxRadiusM)) {
        fail('The drop is further from your destination than you chose.');
      }
      final previous = await PartyMember.db.findFirstRow(
        session,
        where: (t) => t.partyId.equals(partyId) & t.profileId.equals(me.id!),
        transaction: tx,
      );
      if (previous?.status == MemberStatus.declined) {
        fail('The leader declined your request for this party.');
      }
      if (previous?.status == MemberStatus.noShow) {
        fail('This party is no longer available.');
      }
      final row = PartyMember(
        id: previous?.id,
        partyId: partyId,
        profileId: me.id!,
        riderName: seat?.name,
        riderGender: seat?.gender,
        status: instant ? MemberStatus.joined : MemberStatus.requested,
        etaAt: eta,
        tripToken: previous?.tripToken ?? _tripToken(),
      );
      final member = previous == null
          ? await PartyMember.db.insertRow(session, row, transaction: tx)
          : await PartyMember.db.updateRow(session, row, transaction: tx);
      final updated = instant
          ? await _refreshFull(session, party, taken.length + 1, tx)
          : party;
      return (updated, member);
    });
    if (member.status == MemberStatus.joined) {
      await _announceJoined(session, party, member, me);
    } else {
      await broadcast(
        session,
        party,
        PartyEventType.requested,
        memberId: member.id,
      );
    }
    return partyDetail(session, partyId, me);
  }

  Future<Party> _refreshFull(
    Session session,
    Party party,
    int taken,
    Transaction tx,
  ) async {
    if (!formingParty.contains(party.status)) return party;
    final status = taken >= party.seats ? PartyStatus.full : PartyStatus.open;
    if (status == party.status) return party;
    return Party.db.updateRow(
      session,
      party.copyWith(status: status),
      transaction: tx,
    );
  }

  Future<void> _announceJoined(
    Session session,
    Party party,
    PartyMember member,
    Profile profile,
  ) async {
    await broadcast(
      session,
      party,
      PartyEventType.joined,
      memberId: member.id,
      message: member.seatName(profile),
      board: true,
    );
    await postNotice(session, party, joinedNotice(member.seatName(profile)));
  }

  Future<PartyDetail> approve(Session session, int memberId) =>
      _answer(session, memberId, accept: true);

  Future<PartyDetail> decline(Session session, int memberId) =>
      _answer(session, memberId, accept: false);

  Future<PartyDetail> _answer(
    Session session,
    int memberId, {
    required bool accept,
  }) async {
    final me = await requireProfile(session);
    final partyId =
        (await PartyMember.db.findById(session, memberId))?.partyId ??
        fail('That request is gone.');
    final (party, member) = await session.db.transaction((tx) async {
      final party = await lockParty(session, partyId, tx);
      requireLeader(party, me);
      final member = await PartyMember.db.findFirstRow(
        session,
        where: (t) =>
            t.id.equals(memberId) & t.status.equals(MemberStatus.requested),
        transaction: tx,
      );
      if (member == null) fail('That request is gone.');
      if (accept) {
        final taken = await membersOf(session, partyId, transaction: tx);
        if (!isJoinable(party) || taken.length >= party.seats) {
          fail('There is no free seat left.');
        }
        final applicant = await Profile.db.findById(
          session,
          member.profileId,
          transaction: tx,
        );
        if (applicant == null) fail('That request is gone.');
        if (party.womenOnly &&
            !mayUseWomenOnly(applicant, riding: member.riderGender)) {
          fail('This person can no longer join women-only parties.');
        }
        final blocked = await blockedWith(
          session,
          member.profileId,
          transaction: tx,
        );
        if (taken.any((m) => blocked.contains(m.profileId))) {
          fail('This person cannot join because of a block.');
        }
        final saved = await PartyMember.db.updateRow(
          session,
          member.copyWith(
            status: MemberStatus.joined,
            joinedAt: DateTime.now().toUtc(),
          ),
          transaction: tx,
        );
        return (
          await _refreshFull(session, party, taken.length + 1, tx),
          saved,
        );
      }
      return (
        party,
        await PartyMember.db.updateRow(
          session,
          member.copyWith(status: MemberStatus.declined),
          transaction: tx,
        ),
      );
    });
    if (accept) {
      final profile = (await Profile.db.findById(session, member.profileId))!;
      await broadcast(
        session,
        party,
        PartyEventType.approved,
        memberId: memberId,
      );
      await _announceJoined(session, party, member, profile);
    } else {
      await broadcast(
        session,
        party,
        PartyEventType.declined,
        memberId: memberId,
      );
    }
    return partyDetail(session, partyId, me);
  }

  /// Leaves, or takes back a request. A leader hands over to whoever joined
  /// first (for women-only parties, an eligible woman riding herself); the
  /// party is cancelled when nobody eligible is left.
  Future<void> leave(Session session, int partyId) async {
    final me = await requireProfile(session);
    final (
      party,
      member,
      newLeader,
      cancelledReason,
      recheck,
      newShare,
    ) = await session.db.transaction((tx) async {
      var party = await lockParty(session, partyId, tx);
      final member = await requireMember(
        session,
        partyId,
        me,
        status: {
          MemberStatus.requested,
          MemberStatus.joined,
          MemberStatus.here,
        },
        transaction: tx,
      );
      if (party.status == PartyStatus.riding) {
        fail("The ride has started. Tap I've reached when you get there.");
      }
      if (!activeParty.contains(party.status)) fail('This party has ended.');
      await PartyMember.db.updateRow(
        session,
        member.copyWith(status: MemberStatus.left),
        transaction: tx,
      );
      if (member.status == MemberStatus.requested) {
        return (party, member, null, '', const <PartyMember>[], 0);
      }

      final rest = await membersOf(session, partyId, transaction: tx);
      // A practice rider must never become leader or payer.
      if (rest.isEmpty || (party.practice && party.leaderId == me.id)) {
        party = await Party.db.updateRow(
          session,
          party.copyWith(status: PartyStatus.cancelled),
          transaction: tx,
        );
        await _declineRequests(session, partyId, tx);
        return (party, member, null, '', const <PartyMember>[], 0);
      }
      // Their ride leaves with them.
      if (party.payerId == me.id) {
        party = party.copyWith(payerId: null, ridePlate: null);
        await Party.db.updateRow(session, party, transaction: tx);
      }
      PartyMember? newLeader;
      if (party.leaderId == me.id) {
        final nextLeader = party.womenOnly
            ? rest.where((m) => memberMayLeadWomenOnly(m)).firstOrNull
            : rest.first;
        if (nextLeader == null) {
          party = await Party.db.updateRow(
            session,
            party.copyWith(status: PartyStatus.cancelled),
            transaction: tx,
          );
          await _declineRequests(session, partyId, tx);
          return (
            party,
            member,
            null,
            'No eligible leader remained for this women-only party.',
            const <PartyMember>[],
            0,
          );
        }
        newLeader = nextLeader;
        party = await Party.db.updateRow(
          session,
          party.copyWith(leaderId: newLeader.profileId),
          transaction: tx,
        );
      }
      party = await _refreshFull(session, party, rest.length, tx);
      if (party.status == PartyStatus.going &&
          rest.length < 2 &&
          !party.openAtMeet) {
        party = await Party.db.updateRow(
          session,
          party.copyWith(openAtMeet: true),
          transaction: tx,
        );
      }
      final (:reset, :sharePaise) = await _resetHigherShares(
        session,
        party,
        tx,
      );
      return (party, member, newLeader, '', reset, sharePaise);
    });

    final wasRequest = member.status == MemberStatus.requested;
    final cancelled = party.status == PartyStatus.cancelled;
    await broadcast(
      session,
      party,
      cancelled ? PartyEventType.cancelled : PartyEventType.left,
      memberId: member.id,
      message: cancelled
          ? (cancelledReason.isEmpty ? null : cancelledReason)
          : (wasRequest ? null : member.seatName(me)),
      board: !wasRequest,
    );
    if (wasRequest || cancelled) return;
    await postNotice(session, party, leftNotice(member.seatName(me)));
    await _notifyRecheck(session, party, recheck, newShare);
    if (newLeader != null) {
      final name = newLeader.seatName(newLeader.profile!);
      await broadcast(
        session,
        party,
        PartyEventType.leaderChanged,
        memberId: newLeader.id,
        message: name,
      );
      await postNotice(session, party, leaderNotice(name));
    }
  }

  Future<void> _declineRequests(
    Session session,
    int partyId,
    Transaction tx,
  ) => PartyMember.db.updateWhere(
    session,
    where: (t) =>
        t.partyId.equals(partyId) & t.status.equals(MemberStatus.requested),
    columnValues: (t) => [t.status(MemberStatus.declined)],
    transaction: tx,
  );

  /// Applies a leader's change to their locked party.
  Future<Party> _lead(
    Session session,
    Profile me,
    int partyId,
    Future<Party> Function(Party party, Transaction tx) change,
  ) => session.db.transaction((tx) async {
    final party = await lockParty(session, partyId, tx);
    requireLeader(party, me);
    return Party.db.updateRow(
      session,
      await change(party, tx),
      transaction: tx,
    );
  });

  /// Pushes the leaving time back for everyone.
  Future<void> wait(Session session, int partyId, int minutes) async {
    final me = await requireProfile(session);
    if (minutes < 1 || minutes > 15) fail('Wait between 1 and 15 minutes.');
    final party = await _lead(session, me, partyId, (party, tx) async {
      if (!formingParty.contains(party.status) && !party.openAtMeet) {
        fail('The party has already left.');
      }
      final now = DateTime.now().toUtc();
      final from = party.leavesAt.isAfter(now) ? party.leavesAt : now;
      return party.copyWith(leavesAt: from.add(Duration(minutes: minutes)));
    });
    await broadcast(
      session,
      party,
      PartyEventType.waitExtended,
      message: '$minutes',
      board: true,
    );
    await postNotice(session, party, waitNotice(minutes));
  }

  /// Tells the party when the caller will arrive.
  Future<void> updateEta(Session session, int partyId, int etaMinutes) async {
    final me = await requireProfile(session);
    _checkEta(etaMinutes);
    final member = await requireMember(session, partyId, me);
    final party = (await Party.db.findById(session, partyId))!;
    if (!formingParty.contains(party.status) &&
        party.status != PartyStatus.going) {
      fail('The ride has started.');
    }
    await PartyMember.db.updateRow(
      session,
      member.copyWith(etaAt: _inMinutes(etaMinutes)),
      columns: (t) => [t.etaAt],
    );
    await broadcast(
      session,
      party,
      PartyEventType.etaChanged,
      memberId: member.id,
    );
  }

  void _checkFare(int fare) {
    if (fare < 1 || fare > 20000) fail('Enter a fare between ₹1 and ₹20,000.');
  }

  String _shareRupees(int paise) => paise % 100 == 0
      ? '₹${paise ~/ 100}'
      : '₹${(paise / 100).toStringAsFixed(2)}';

  /// Sets members back to `joined` when their current share is higher than the
  /// share they agreed to at check-in. Lower or equal shares stay checked in.
  Future<({List<PartyMember> reset, int sharePaise})> _resetHigherShares(
    Session session,
    Party party,
    Transaction tx,
  ) async {
    if (party.status != PartyStatus.going) {
      return (reset: const <PartyMember>[], sharePaise: 0);
    }
    final members = await membersOf(session, party.id!, transaction: tx);
    if (members.isEmpty) {
      return (reset: const <PartyMember>[], sharePaise: 0);
    }
    final newShare = equalSharePaise(party.quotedFare, members.length);
    final reset = <PartyMember>[];
    for (final m in members) {
      if (m.status == MemberStatus.here &&
          (m.agreedShare == null || newShare > m.agreedShare!)) {
        await PartyMember.db.updateRow(
          session,
          m.copyWith(status: MemberStatus.joined, agreedShare: null),
          columns: (t) => [t.status, t.agreedShare],
          transaction: tx,
        );
        reset.add(m);
      }
    }
    return (reset: reset, sharePaise: newShare);
  }

  Future<void> _notifyRecheck(
    Session session,
    Party party,
    List<PartyMember> reset,
    int sharePaise,
  ) async {
    if (reset.isEmpty) return;
    final message =
        'Your share is now ${_shareRupees(sharePaise)}. Check in again.';
    for (final m in reset) {
      await broadcast(
        session,
        party,
        PartyEventType.fare,
        memberId: m.id,
        message: message,
      );
    }
  }

  /// Changes the quoted fare and tells everyone. Only members whose share is
  /// now higher than they agreed must check in again.
  Future<void> updateFare(Session session, int partyId, int quotedFare) async {
    final me = await requireProfile(session);
    _checkFare(quotedFare);
    final (party, recheck, newShare) = await session.db.transaction((tx) async {
      final party = await lockParty(session, partyId, tx);
      requireLeader(party, me);
      if (!formingParty.contains(party.status) &&
          party.status != PartyStatus.going) {
        fail("You can't change the fare once the ride has started.");
      }
      final updated = await Party.db.updateRow(
        session,
        party.copyWith(quotedFare: quotedFare),
        transaction: tx,
      );
      final (:reset, :sharePaise) = await _resetHigherShares(
        session,
        updated,
        tx,
      );
      return (updated, reset, sharePaise);
    });
    await broadcast(
      session,
      party,
      PartyEventType.fare,
      message: '$quotedFare',
      board: true,
    );
    await postNotice(session, party, fareNotice(quotedFare));
    await _notifyRecheck(session, party, recheck, newShare);
    if (party.practice &&
        party.status == PartyStatus.going &&
        recheck.isNotEmpty) {
      await schedulePracticeHere(session, partyId);
    }
  }

  /// Moves the party to Meet. When alone, the party stays open on the board
  /// so someone nearby can still join until the ride starts.
  Future<void> go(Session session, int partyId) async {
    final me = await requireProfile(session);
    final (party, declinedIds) = await session.db.transaction((tx) async {
      final party = await lockParty(session, partyId, tx);
      requireLeader(party, me);
      if (!formingParty.contains(party.status)) {
        fail('The party is already on its way.');
      }
      final members = await membersOf(session, partyId, transaction: tx);
      final solo = members.length < 2;
      var declined = <int>[];
      if (!solo) {
        final pending = await PartyMember.db.find(
          session,
          where: (t) =>
              t.partyId.equals(partyId) &
              t.status.equals(MemberStatus.requested),
          transaction: tx,
        );
        declined = [for (final m in pending) m.id!];
        await _declineRequests(session, partyId, tx);
      }
      // Avoid colours other parties are meeting under at this pickup point.
      final nearby = await Party.db.find(
        session,
        where: (t) =>
            t.placeId.equals(party.placeId) &
            t.status.equals(PartyStatus.going),
        transaction: tx,
      );
      final used = {for (final p in nearby) p.colorIndex};
      final start = partyId % goColorCount;
      final order = [
        for (var i = 0; i < goColorCount; i++) (start + i) % goColorCount,
      ];
      final minLeavesAt = DateTime.now().toUtc().add(
        const Duration(minutes: 5),
      );
      final colorIndex = order.firstWhere(
        (c) => !used.contains(c),
        orElse: () => start,
      );
      final flashPattern = goFlashPatterns[colorIndex % goFlashPatterns.length];
      final updated = await Party.db.updateRow(
        session,
        party.copyWith(
          status: PartyStatus.going,
          openAtMeet: solo,
          leavesAt: solo && party.leavesAt.isBefore(minLeavesAt)
              ? minLeavesAt
              : party.leavesAt,
          colorIndex: colorIndex,
          flashPattern: flashPattern,
        ),
        transaction: tx,
      );
      return (updated, declined);
    });
    for (final memberId in declinedIds) {
      await broadcast(
        session,
        party,
        PartyEventType.declined,
        memberId: memberId,
        message: 'The party left before the leader answered you.',
      );
    }
    String? banner;
    if (!party.womenOnly && !party.practice) {
      final area = await Area.db.findById(session, party.areaId);
      final colorName =
          goColorNames[(party.colorIndex ?? 0) % goColorNames.length];
      final label = area?.locality ?? 'A';
      banner = '$label group: look for $colorName';
    }
    await broadcast(
      session,
      party,
      PartyEventType.go,
      board: !party.practice,
      boardMessage: banner,
    );
    await postNotice(session, party, goNotice);
    if (party.practice) {
      await schedulePracticeHere(session, partyId);
    }
  }

  /// Checks the caller in at the meeting point and accepts their share of the
  /// quote. Anyone who doesn't want to pay that can leave instead.
  Future<void> imHere(Session session, int partyId) async {
    final me = await requireProfile(session);
    final (party, member) = await session.db.transaction((tx) async {
      final party = await lockParty(session, partyId, tx);
      final member = await requireMember(
        session,
        partyId,
        me,
        status: {MemberStatus.joined, MemberStatus.here},
        transaction: tx,
      );
      if (party.status != PartyStatus.going) {
        fail('You can check in once the leader taps Go.');
      }
      final members = await membersOf(session, partyId, transaction: tx);
      final sharePaise = equalSharePaise(party.quotedFare, members.length);
      final updated = await PartyMember.db.updateRow(
        session,
        member.copyWith(
          status: MemberStatus.here,
          etaAt: DateTime.now().toUtc(),
          agreedShare: sharePaise,
        ),
        columns: (t) => [t.status, t.etaAt, t.agreedShare],
        transaction: tx,
      );
      return (party, updated);
    });
    await broadcast(session, party, PartyEventType.here, memberId: member.id);
  }

  /// Makes one co-rider's phone flash and buzz.
  Future<void> find(Session session, int partyId, int memberId) async {
    final me = await requireProfile(session);
    await requireMember(session, partyId, me);
    final members = await membersOf(session, partyId);
    if (!members.any((m) => m.id == memberId)) {
      fail('They are not in this party any more.');
    }
    final party = (await Party.db.findById(session, partyId))!;
    if (!activeParty.contains(party.status)) fail('This party has ended.');
    await broadcast(
      session,
      party,
      PartyEventType.find,
      memberId: memberId,
      message: me.shownName,
    );
  }

  /// Goes without someone who isn't at the meeting point. It counts as a
  /// no-show only if both the leaving time and their own arrival time passed.
  Future<void> leaveBehind(Session session, int memberId) async {
    final me = await requireProfile(session);
    final partyId =
        (await PartyMember.db.findById(session, memberId))?.partyId ??
        fail('They are not in this party any more.');
    final (party, name, recheck, newShare) = await session.db.transaction((
      tx,
    ) async {
      var party = await lockParty(session, partyId, tx);
      requireLeader(party, me);
      if (party.status != PartyStatus.going) fail('Tap Go first.');
      final members = await membersOf(session, partyId, transaction: tx);
      final member = members.where((m) => m.id == memberId).firstOrNull;
      if (member == null) fail('They are not in this party any more.');
      if (member.profileId == me.id) fail("You can't leave yourself behind.");
      if (member.status != MemberStatus.joined) {
        fail('They have already checked in.');
      }
      final now = DateTime.now().toUtc();
      final late = now.isAfter(party.leavesAt) && now.isAfter(member.etaAt);
      await PartyMember.db.updateRow(
        session,
        member.copyWith(
          status: late ? MemberStatus.noShow : MemberStatus.left,
        ),
        columns: (t) => [t.status],
        transaction: tx,
      );
      if (party.payerId == member.profileId) {
        party = await Party.db.updateRow(
          session,
          party.copyWith(payerId: null, ridePlate: null),
          transaction: tx,
        );
      }
      if (members.length - 1 < 2 && !party.openAtMeet) {
        party = await Party.db.updateRow(
          session,
          party.copyWith(openAtMeet: true),
          transaction: tx,
        );
      }
      final (:reset, :sharePaise) = await _resetHigherShares(
        session,
        party,
        tx,
      );
      return (party, member.seatName(member.profile!), reset, sharePaise);
    });
    await broadcast(
      session,
      party,
      PartyEventType.noShow,
      memberId: memberId,
      message: name,
    );
    await postNotice(session, party, leftNotice(name));
    await _notifyRecheck(session, party, recheck, newShare);
    if (party.practice &&
        party.status == PartyStatus.going &&
        recheck.isNotEmpty) {
      await schedulePracticeHere(session, partyId);
    }
  }

  /// Says which vehicle to look for. Whoever found it pays the driver, so the
  /// others owe them. Only they can correct it, but the leader can replace it.
  Future<void> foundRide(Session session, int partyId, String plate) async {
    final me = await requireProfile(session);
    final digits = plate.trim();
    if (!RegExp(r'^\d{1,4}$').hasMatch(digits)) {
      fail('Enter the last 4 digits on the number plate.');
    }
    final number = digits.padLeft(4, '0');
    final party = await session.db.transaction((tx) async {
      final party = await lockParty(session, partyId, tx);
      await requireMember(session, partyId, me, transaction: tx);
      if (party.status != PartyStatus.going &&
          party.status != PartyStatus.riding) {
        fail('You can add the ride once the leader taps Go.');
      }
      final found = party.ridePlate != null;
      if (found && payerOf(party) != me.id && party.leaderId != me.id) {
        fail('Someone already found a ride. Ask them to change it.');
      }
      return Party.db.updateRow(
        session,
        party.copyWith(ridePlate: number, payerId: me.id),
        transaction: tx,
      );
    });
    // Do not send the number plate in the live event: waiting applicants
    // receive party events too and reload without the plate.
    await broadcast(
      session,
      party,
      PartyEventType.rideFound,
    );
    await postNotice(session, party, rideNotice(me.shownName, number));
  }

  /// The leader has a vehicle and the ride begins. Everyone, including the
  /// leader, must have checked in to accept the quote.
  Future<void> startRide(Session session, int partyId) async {
    final me = await requireProfile(session);
    final party = await _lead(session, me, partyId, (party, tx) async {
      if (party.status != PartyStatus.going) fail('Tap Go first.');
      final members = await membersOf(session, partyId, transaction: tx);
      for (final m in members) {
        if (m.status != MemberStatus.here) {
          fail(
            m.profileId == me.id
                ? 'Check in first before starting the ride.'
                : "${m.seatName(m.profile!)} hasn't checked in yet. "
                      'Wait, or go without them.',
          );
        }
      }
      await _declineRequests(session, partyId, tx);
      return party.copyWith(
        status: PartyStatus.riding,
        openAtMeet: false,
        startedAt: DateTime.now().toUtc(),
      );
    });
    await broadcast(session, party, PartyEventType.riding, board: true);
  }

  /// Ends the ride and shows every member their share and the ride summary. It
  /// marks nobody as reached, because their emergency contact relies on that.
  Future<void> finish(Session session, int partyId) async {
    final me = await requireProfile(session);
    final party = await _lead(session, me, partyId, (party, tx) async {
      if (party.status != PartyStatus.riding) fail('There is no ride to end.');
      return party.copyWith(
        status: PartyStatus.done,
        doneAt: DateTime.now().toUtc(),
      );
    });
    await broadcast(session, party, PartyEventType.done);
    if (party.practice) {
      await schedulePracticeReached(session, partyId);
    }
  }

  /// Records, or takes back, that a member did not pay back their share. Only
  /// the person who paid the driver can say so.
  Future<PartyDetail> markUnpaid(
    Session session,
    int memberId,
    bool unpaid,
  ) async {
    final me = await requireProfile(session);
    final member = await PartyMember.db.findById(session, memberId);
    if (member == null || !seated.contains(member.status)) {
      fail('They were not on this ride.');
    }
    final party = (await Party.db.findById(session, member.partyId))!;
    if (payerOf(party) != me.id) {
      fail('Only the person who paid the driver can do that.');
    }
    if (member.profileId == me.id) fail("You can't mark yourself.");
    if (party.status != PartyStatus.done) fail('Finish the ride first.');
    await PartyMember.db.updateRow(
      session,
      member.copyWith(unpaid: unpaid),
      columns: (t) => [t.unpaid],
    );
    await broadcast(
      session,
      party,
      PartyEventType.paymentMarked,
      memberId: memberId,
    );
    return partyDetail(session, party.id!, me);
  }

  /// Ends the caller's trip. The last one ends the ride for everyone.
  Future<void> reached(Session session, int partyId) async {
    final me = await requireProfile(session);
    final (party, member, isLast) = await session.db.transaction((tx) async {
      var party = await lockParty(session, partyId, tx);
      if (party.status != PartyStatus.riding &&
          party.status != PartyStatus.done) {
        fail("The ride hasn't started yet.");
      }
      final member = await requireMember(session, partyId, me, transaction: tx);
      final now = DateTime.now().toUtc();
      if (member.status != MemberStatus.reached) {
        await PartyMember.db.updateRow(
          session,
          member.copyWith(status: MemberStatus.reached, reachedAt: now),
          transaction: tx,
        );
      }
      final members = await membersOf(session, partyId, transaction: tx);
      final isLast =
          party.status == PartyStatus.riding &&
          members.every((m) => m.status == MemberStatus.reached);
      if (isLast) {
        party = await Party.db.updateRow(
          session,
          party.copyWith(status: PartyStatus.done, doneAt: now),
          transaction: tx,
        );
      }
      return (party, member, isLast);
    });
    await broadcast(
      session,
      party,
      PartyEventType.reached,
      memberId: member.id,
      message: member.seatName(me),
    );
    if (isLast) await broadcast(session, party, PartyEventType.done);
  }

  Future<PartyDetail> get(Session session, int partyId) async =>
      partyDetail(session, partyId, await requireProfile(session));

  /// The party the caller should be looking at, if any.
  Future<PartyDetail?> current(Session session) async {
    final me = await requireProfile(session);
    await closeAbandoned(session, me.id!);
    final mine = await PartyMember.db.find(
      session,
      where: (t) =>
          t.profileId.equals(me.id!) &
          t.status.inSet({MemberStatus.requested, ...seated}) &
          t.dismissedAt.equals(null),
      orderBy: (t) => t.joinedAt.desc(),
      limit: 10,
    );
    final recent = DateTime.now().toUtc().subtract(const Duration(hours: 1));
    for (final member in mine) {
      final party = (await Party.db.findById(session, member.partyId))!;
      if (party.womenOnly && me.gender != Gender.female) continue;
      final justDone =
          party.status == PartyStatus.done &&
          member.status != MemberStatus.requested &&
          (party.doneAt?.isAfter(recent) ?? false);
      if (activeParty.contains(party.status) || justDone) {
        return partyDetail(session, party.id!, me);
      }
    }
    return null;
  }

  /// Closes a finished ride, so the app goes back to the board.
  Future<void> dismiss(Session session, int partyId) async {
    final me = await requireProfile(session);
    final member = await requireMember(session, partyId, me);
    final party = (await Party.db.findById(session, partyId))!;
    if (party.status != PartyStatus.done &&
        member.status != MemberStatus.reached) {
      fail("The ride isn't over yet.");
    }
    await PartyMember.db.updateRow(
      session,
      member.copyWith(dismissedAt: DateTime.now().toUtc()),
      columns: (t) => [t.dismissedAt],
    );
  }

  /// A private web page about the caller's own trip, for someone they trust.
  Future<String> tripLink(Session session, int partyId) async {
    final me = await requireProfile(session);
    final member = await requireMember(session, partyId, me);
    final web = session.serverpod.config.webServer!;
    final standardPort =
        web.publicPort == 0 || web.publicPort == 80 || web.publicPort == 443;
    return Uri(
      scheme: web.publicScheme,
      host: web.publicHost,
      port: standardPort ? null : web.publicPort,
      pathSegments: ['trip', member.tripToken],
    ).toString();
  }
}
