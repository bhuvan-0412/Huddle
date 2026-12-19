import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'party_rules.dart';

/// How reliable someone has been, shown next to their name.
typedef History = ({int rides, int noShows, int unpaid});

Future<Map<int, History>> historiesOf(
  Session session,
  Set<int> profileIds,
) async {
  if (profileIds.isEmpty) return {};
  final history = await PartyMember.db.find(
    session,
    where: (t) =>
        t.profileId.inSet(profileIds) &
        t.status.inSet({...seated, MemberStatus.noShow}),
  );
  if (history.isEmpty) {
    return {
      for (final id in profileIds) id: (rides: 0, noShows: 0, unpaid: 0),
    };
  }
  final partyIds = {for (final m in history) m.partyId};
  final parties = await Party.db.find(
    session,
    where: (t) => t.id.inSet(partyIds),
  );
  final practiceIds = {
    for (final p in parties)
      if (p.practice) p.id!,
  };
  final realHistory = [
    for (final m in history)
      if (!practiceIds.contains(m.partyId)) m,
  ];
  final candidateDone = {
    for (final p in parties)
      if (!p.practice && p.status == PartyStatus.done && p.startedAt != null)
        p.id!,
  };
  // Only count rides with two or more seated members (solo rides don't count).
  final sharedDone = <int>{};
  if (candidateDone.isNotEmpty) {
    final seatedInDone = await PartyMember.db.find(
      session,
      where: (t) => t.partyId.inSet(candidateDone) & t.status.inSet(seated),
    );
    final counts = <int, int>{};
    for (final m in seatedInDone) {
      counts.update(m.partyId, (n) => n + 1, ifAbsent: () => 1);
    }
    for (final entry in counts.entries) {
      if (entry.value >= 2) sharedDone.add(entry.key);
    }
  }
  int count(int id, bool Function(PartyMember) test) =>
      realHistory.where((m) => m.profileId == id && test(m)).length;
  return {
    for (final id in profileIds)
      id: (
        rides: count(
          id,
          (m) => sharedDone.contains(m.partyId) && seated.contains(m.status),
        ),
        noShows: count(id, (m) => m.status == MemberStatus.noShow),
        unpaid: count(id, (m) => m.unpaid),
      ),
  };
}

/// Everyone [profileId] has blocked or been blocked by.
Future<Set<int>> blockedWith(
  Session session,
  int profileId, {
  Transaction? transaction,
}) async {
  final blocks = await Block.db.find(
    session,
    where: (t) => t.blockerId.equals(profileId) | t.blockedId.equals(profileId),
    transaction: transaction,
  );
  return {
    for (final b in blocks)
      b.blockerId == profileId ? b.blockedId : b.blockerId,
  };
}
