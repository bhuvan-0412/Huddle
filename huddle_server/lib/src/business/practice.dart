import 'package:serverpod/serverpod.dart';

import '../generated/future_calls.dart';
import '../generated/protocol.dart';
import 'chat.dart';
import 'live.dart';
import 'matching.dart';
import 'party_rules.dart';
import 'phrasebook.dart';

const practiceAshaPhone = 'practice-asha';
const practiceRaviPhone = 'practice-ravi';

/// Step identifiers for [advancePractice].
abstract class PracticeStep {
  static const joinAsha = 'join_asha';
  static const joinRavi = 'join_ravi';
  static const hereAsha = 'here_asha';
  static const hereRavi = 'here_ravi';
  static const reachedAsha = 'reached_asha';
  static const reachedRavi = 'reached_ravi';
}

/// Creates or fetches the two built-in practice rider profiles idempotently.
/// Their phones are non-numeric strings so nobody can ever sign in as them.
Future<Profile> _ensurePracticeProfile(
  Session session, {
  required String phone,
  required String name,
  required Gender gender,
  Transaction? transaction,
}) async {
  final existing = await Profile.db.findFirstRow(
    session,
    where: (t) => t.phone.equals(phone),
    transaction: transaction,
  );
  if (existing != null) return existing;
  final inserted = await Profile.db.insert(
    session,
    [
      Profile(
        authUserId: const Uuid().v4obj(),
        phone: phone,
        username: name,
        displayName: name,
        showUsername: true,
        gender: gender,
        language: AppLanguage.en,
        emergencyContact: '',
        practice: true,
        completedAt: DateTime.now().toUtc(),
      ),
    ],
    ignoreConflicts: true,
    transaction: transaction,
  );
  if (inserted.isNotEmpty) return inserted.first;
  return (await Profile.db.findFirstRow(
    session,
    where: (t) => t.phone.equals(phone),
    transaction: transaction,
  ))!;
}

/// Advances a single timed step of a practice ride. Safe to call directly in
/// tests or from [PracticeFutureCall]. Every step re-reads the party under
/// [lockParty] and is a no-op if the party moved on, was cancelled, or the step
/// already completed.
Future<void> advancePractice(
  Session session,
  int partyId,
  String step,
) async {
  final isAsha =
      step == PracticeStep.joinAsha ||
      step == PracticeStep.hereAsha ||
      step == PracticeStep.reachedAsha;
  final phone = isAsha ? practiceAshaPhone : practiceRaviPhone;
  final name = isAsha ? 'Practice Asha' : 'Practice Ravi';
  final gender = isAsha ? Gender.female : Gender.male;

  if (step == PracticeStep.joinAsha || step == PracticeStep.joinRavi) {
    final result = await session.db.transaction((tx) async {
      final party = await Party.db.findById(
        session,
        partyId,
        transaction: tx,
        lockMode: LockMode.forUpdate,
      );
      if (party == null || !party.practice) return null;
      if (!formingParty.contains(party.status) &&
          !(party.status == PartyStatus.going && party.openAtMeet)) {
        return null;
      }
      final profile = await _ensurePracticeProfile(
        session,
        phone: phone,
        name: name,
        gender: gender,
        transaction: tx,
      );
      final existing = await PartyMember.db.findFirstRow(
        session,
        where: (t) =>
            t.partyId.equals(partyId) & t.profileId.equals(profile.id!),
        transaction: tx,
      );
      if (existing != null) return null;
      final seatedMembers = await membersOf(session, partyId, transaction: tx);
      if (seatedMembers.length >= party.seats) return null;
      final member = await PartyMember.db.insertRow(
        session,
        PartyMember(
          partyId: partyId,
          profileId: profile.id!,
          status: MemberStatus.joined,
          etaAt: DateTime.now().toUtc(),
          tripToken: const Uuid().v4(),
        ),
        transaction: tx,
      );
      // A party at Meet stays there. Only a gathering one becomes full.
      final updated =
          formingParty.contains(party.status) &&
              seatedMembers.length + 1 >= party.seats
          ? await Party.db.updateRow(
              session,
              party.copyWith(status: PartyStatus.full),
              transaction: tx,
            )
          : party;
      return (party: updated, member: member, profile: profile);
    });
    if (result == null) return;
    await broadcast(
      session,
      result.party,
      PartyEventType.joined,
      memberId: result.member.id,
      message: result.profile.username,
    );
    await postNotice(
      session,
      result.party,
      joinedNotice(result.profile.username),
    );
    if (result.party.status == PartyStatus.going) {
      await _schedule(session, partyId, [
        (
          isAsha ? PracticeStep.hereAsha : PracticeStep.hereRavi,
          const Duration(seconds: 3),
        ),
      ]);
    }
    return;
  }

  if (step == PracticeStep.hereAsha || step == PracticeStep.hereRavi) {
    final result = await session.db.transaction((tx) async {
      final party = await Party.db.findById(
        session,
        partyId,
        transaction: tx,
        lockMode: LockMode.forUpdate,
      );
      if (party == null || !party.practice) return null;
      if (party.status != PartyStatus.going) return null;
      final profile = await Profile.db.findFirstRow(
        session,
        where: (t) => t.phone.equals(phone),
        transaction: tx,
      );
      if (profile == null) return null;
      final member = await PartyMember.db.findFirstRow(
        session,
        where: (t) =>
            t.partyId.equals(partyId) &
            t.profileId.equals(profile.id!) &
            t.status.equals(MemberStatus.joined),
        transaction: tx,
      );
      if (member == null) return null;
      final members = await membersOf(session, partyId, transaction: tx);
      final sharePaise = equalSharePaise(party.quotedFare, members.length);
      final saved = await PartyMember.db.updateRow(
        session,
        member.copyWith(
          status: MemberStatus.here,
          etaAt: DateTime.now().toUtc(),
          agreedShare: sharePaise,
        ),
        columns: (t) => [t.status, t.etaAt, t.agreedShare],
        transaction: tx,
      );
      return (party: party, member: saved);
    });
    if (result == null) return;
    await broadcast(
      session,
      result.party,
      PartyEventType.here,
      memberId: result.member.id,
    );
    return;
  }

  if (step == PracticeStep.reachedAsha || step == PracticeStep.reachedRavi) {
    final result = await session.db.transaction((tx) async {
      final party = await Party.db.findById(
        session,
        partyId,
        transaction: tx,
        lockMode: LockMode.forUpdate,
      );
      if (party == null || !party.practice) return null;
      if (party.status != PartyStatus.done) return null;
      final profile = await Profile.db.findFirstRow(
        session,
        where: (t) => t.phone.equals(phone),
        transaction: tx,
      );
      if (profile == null) return null;
      final member = await PartyMember.db.findFirstRow(
        session,
        where: (t) =>
            t.partyId.equals(partyId) &
            t.profileId.equals(profile.id!) &
            t.status.inSet({MemberStatus.joined, MemberStatus.here}),
        transaction: tx,
      );
      if (member == null) return null;
      final saved = await PartyMember.db.updateRow(
        session,
        member.copyWith(
          status: MemberStatus.reached,
          reachedAt: DateTime.now().toUtc(),
        ),
        columns: (t) => [t.status, t.reachedAt],
        transaction: tx,
      );
      return (party: party, member: saved, profile: profile);
    });
    if (result == null) return;
    await broadcast(
      session,
      result.party,
      PartyEventType.reached,
      memberId: result.member.id,
      message: result.profile.username,
    );
  }
}

/// Schedules practice rider actions via Serverpod future calls.
Future<void> schedulePracticeJoin(Session session, int partyId) =>
    _schedule(session, partyId, const [
      (PracticeStep.joinAsha, Duration(seconds: 2)),
      (PracticeStep.joinRavi, Duration(seconds: 5)),
    ]);

/// Schedules practice rider check-ins after Go or a fare change.
Future<void> schedulePracticeHere(Session session, int partyId) =>
    _schedule(session, partyId, const [
      (PracticeStep.hereAsha, Duration(seconds: 3)),
      (PracticeStep.hereRavi, Duration(seconds: 6)),
    ]);

/// Schedules practice rider arrivals after the ride ends.
Future<void> schedulePracticeReached(Session session, int partyId) =>
    _schedule(session, partyId, const [
      (PracticeStep.reachedAsha, Duration(seconds: 4)),
      (PracticeStep.reachedRavi, Duration(seconds: 8)),
    ]);

Future<void> _schedule(
  Session session,
  int partyId,
  List<(String, Duration)> steps,
) async {
  try {
    for (final (step, delay) in steps) {
      await session.serverpod.futureCalls
          .callWithDelay(delay)
          .practice
          .advance(partyId, step);
    }
  } catch (error, stackTrace) {
    if (session.serverpod.runMode != 'test') {
      session.log(
        'Failed to schedule practice step: $error',
        level: LogLevel.warning,
        stackTrace: stackTrace,
      );
    }
  }
}
