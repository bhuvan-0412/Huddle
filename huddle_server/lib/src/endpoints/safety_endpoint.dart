import 'package:serverpod/serverpod.dart';

import '../business/access.dart';
import '../business/errors.dart';
import '../business/party_rules.dart';
import '../generated/protocol.dart';

/// Reporting and blocking people met in a party.
class SafetyEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// The other person, after checking that both were in the same party.
  Future<PartyMember> _metMember(
    Session session,
    Profile me,
    int memberId,
  ) async {
    const met = {
      MemberStatus.requested,
      MemberStatus.left,
      MemberStatus.noShow,
      ...seated,
    };
    final other = await PartyMember.db.findById(session, memberId);
    if (other == null) fail('That person was not found.');
    final mine = await requireMember(session, other.partyId, me, status: met);
    if (mine.id == other.id) fail("You can't do that to yourself.");
    return other;
  }

  /// Keeps both people out of each other's parties from now on.
  Future<void> block(Session session, int memberId) async {
    final me = await requireProfile(session);
    await _block(session, me, await _metMember(session, me, memberId));
  }

  Future<void> _block(Session session, Profile me, PartyMember other) =>
      Block.db.insert(session, [
        Block(blockerId: me.id!, blockedId: other.profileId),
      ], ignoreConflicts: true);

  /// Saves a report for the Huddle team and blocks the person.
  Future<void> report(
    Session session,
    int memberId,
    ReportReason reason,
    String note,
  ) async {
    final me = await requireProfile(session);
    final other = await _metMember(session, me, memberId);
    if (note.length > 1000) fail('Keep the details under 1000 characters.');
    if (reason == ReportReason.notAWoman) {
      final party = await Party.db.findById(session, other.partyId);
      if (!party!.womenOnly) fail('That reason is for women-only parties.');
    }
    await Report.db.insertRow(
      session,
      Report(
        reporterId: me.id!,
        reportedId: other.profileId,
        partyId: other.partyId,
        reason: reason,
        note: note.trim(),
      ),
    );
    await _block(session, me, other);
    if (reason == ReportReason.notAWoman) {
      await _pauseWomenOnly(session, other.profileId);
    }
  }

  /// Two different riders are enough to stop someone using women-only parties.
  Future<void> _pauseWomenOnly(Session session, int profileId) async {
    final reports = await Report.db.find(
      session,
      where: (t) =>
          t.reportedId.equals(profileId) &
          t.reason.equals(ReportReason.notAWoman),
    );
    if ({for (final r in reports) r.reporterId}.length < 2) return;
    await Profile.db.updateWhere(
      session,
      where: (t) => t.id.equals(profileId) & t.womenOnlyPausedAt.equals(null),
      columnValues: (t) => [t.womenOnlyPausedAt(DateTime.now().toUtc())],
    );
  }

  Future<List<BlockedPerson>> blocked(Session session) async {
    final me = await requireProfile(session);
    final blocks = await Block.db.find(
      session,
      where: (t) => t.blockerId.equals(me.id!),
      orderBy: (t) => t.createdAt.desc(),
      include: Block.include(blocked: Profile.include()),
    );
    return [
      for (final b in blocks)
        BlockedPerson(id: b.id!, shownName: b.blocked!.shownName),
    ];
  }

  Future<void> unblock(Session session, int blockId) async {
    final me = await requireProfile(session);
    await Block.db.deleteWhere(
      session,
      where: (t) => t.id.equals(blockId) & t.blockerId.equals(me.id!),
    );
  }
}
