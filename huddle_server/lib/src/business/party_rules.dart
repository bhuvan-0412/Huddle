import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'errors.dart';

/// Members who hold a seat and share the fare.
const seated = {MemberStatus.joined, MemberStatus.here, MemberStatus.reached};

/// Parties that have not ended.
const activeParty = {
  PartyStatus.open,
  PartyStatus.full,
  PartyStatus.going,
  PartyStatus.riding,
};

const formingParty = {PartyStatus.open, PartyStatus.full};

/// Whether a stranger (or pending request) can still take a seat in [party].
/// A full party is still refused by the seat count under the lock.
bool isJoinable(Party party) =>
    party.status == PartyStatus.open ||
    (party.status == PartyStatus.going && party.openAtMeet);

Future<List<PartyMember>> membersOf(
  Session session,
  int partyId, {
  Set<MemberStatus> status = seated,
  Transaction? transaction,
}) => PartyMember.db.find(
  session,
  where: (t) => t.partyId.equals(partyId) & t.status.inSet(status),
  orderByList: (t) => [t.joinedAt, t.id],
  include: PartyMember.include(profile: Profile.include()),
  transaction: transaction,
);

/// Loads and locks a party, so changes to its seats and status are serialised.
Future<Party> lockParty(Session session, int partyId, Transaction tx) async =>
    await Party.db.findById(
      session,
      partyId,
      transaction: tx,
      lockMode: LockMode.forUpdate,
    ) ??
    fail('This party is no longer available.');

/// The caller's own row in a party they are part of.
Future<PartyMember> requireMember(
  Session session,
  int partyId,
  Profile profile, {
  Set<MemberStatus> status = seated,
  Transaction? transaction,
}) async =>
    await PartyMember.db.findFirstRow(
      session,
      where: (t) =>
          t.partyId.equals(partyId) &
          t.profileId.equals(profile.id!) &
          t.status.inSet(status),
      transaction: transaction,
    ) ??
    fail("You're not in this party.");

/// Who pays the driver: whoever found the ride, or the leader.
int payerOf(Party party) => party.payerId ?? party.leaderId;

void requireLeader(Party party, Profile profile) {
  if (party.leaderId != profile.id) fail('Only the leader can do that.');
}

/// Closes parties that were abandoned, so nobody is stuck in one.
Future<void> closeAbandoned(
  Session session,
  int profileId, {
  Transaction? transaction,
}) async {
  final now = DateTime.now().toUtc();
  final mine = await PartyMember.db.find(
    session,
    where: (t) =>
        t.profileId.equals(profileId) &
        t.status.inSet({MemberStatus.requested, ...seated}),
    transaction: transaction,
  );
  if (mine.isEmpty) return;
  final ids = {for (final m in mine) m.partyId};
  await Party.db.updateWhere(
    session,
    where: (t) =>
        t.id.inSet(ids) &
        t.status.inSet(formingParty) &
        (t.leavesAt < now.subtract(const Duration(minutes: 20))),
    columnValues: (t) => [t.status(PartyStatus.cancelled)],
    transaction: transaction,
  );
  await Party.db.updateWhere(
    session,
    where: (t) =>
        t.id.inSet(ids) &
        t.status.inSet({PartyStatus.going, PartyStatus.riding}) &
        (t.leavesAt < now.subtract(const Duration(hours: 4))),
    columnValues: (t) => [t.status(PartyStatus.done), t.doneAt(now)],
    transaction: transaction,
  );
}

/// Locks the caller and checks they are free to start or join a party.
Future<void> requireFree(
  Session session,
  Profile profile,
  Transaction tx,
) async {
  await Profile.db.lockRows(
    session,
    where: (t) => t.id.equals(profile.id!),
    lockMode: LockMode.forUpdate,
    transaction: tx,
  );
  await closeAbandoned(session, profile.id!, transaction: tx);
  final mine = await PartyMember.db.find(
    session,
    where: (t) =>
        t.profileId.equals(profile.id!) &
        t.status.inSet({
          MemberStatus.requested,
          MemberStatus.joined,
          MemberStatus.here,
        }),
    transaction: tx,
  );
  if (mine.isEmpty) return;
  final busy = await Party.db.count(
    session,
    where: (t) =>
        t.id.inSet({for (final m in mine) m.partyId}) &
        t.status.inSet(activeParty),
    transaction: tx,
  );
  if (busy > 0) fail("You're already in a party. Leave it first.");
}
