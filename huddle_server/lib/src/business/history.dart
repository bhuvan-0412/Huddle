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
  final done = {
    if (history.isNotEmpty)
      for (final p in await Party.db.find(
        session,
        where: (t) =>
            t.id.inSet({for (final m in history) m.partyId}) &
            t.status.equals(PartyStatus.done) &
            t.startedAt.notEquals(null),
      ))
        p.id,
  };
  int count(int id, bool Function(PartyMember) test) =>
      history.where((m) => m.profileId == id && test(m)).length;
  return {
    for (final id in profileIds)
      id: (
        rides: count(
          id,
          (m) => done.contains(m.partyId) && seated.contains(m.status),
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
