import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'errors.dart';

/// How long a group stays open after creation or its most recent party.
const groupOpenDuration = Duration(hours: 6);

/// How long someone counts as waiting after choosing where they're going.
const goingFor = Duration(minutes: 45);

/// Easy-to-read alphabet (no 0/O/1/I) for random group codes.
const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
final _secure = Random.secure();

/// Generates a random, easy-to-read code of at least [length] characters using
/// a cryptographically secure random source.
String generateGroupCode({int length = 8}) {
  assert(length >= 8);
  return String.fromCharCodes([
    for (var i = 0; i < length; i++)
      _alphabet.codeUnitAt(_secure.nextInt(_alphabet.length)),
  ]);
}

/// Returns whether a group has passed its closing time.
bool isGroupClosed(Place place, {DateTime? now}) {
  if (!place.group || place.closesAt == null) return false;
  return !place.closesAt!.isAfter(now ?? DateTime.now().toUtc());
}

/// Grants [profileId] access to open, read, join, and watch [placeId].
Future<void> grantGroupAccess(
  Session session,
  int placeId,
  int profileId, {
  Transaction? transaction,
}) => GroupAccess.db.insert(
  session,
  [GroupAccess(placeId: placeId, profileId: profileId)],
  ignoreConflicts: true,
  transaction: transaction,
);

/// Refuses access to a group unless [profile] has opened it with its code.
Future<void> requireGroupAccess(
  Session session,
  Place place,
  Profile profile, {
  Transaction? transaction,
}) async {
  if (!place.group) return;
  final row = await GroupAccess.db.findFirstRow(
    session,
    where: (t) => t.placeId.equals(place.id!) & t.profileId.equals(profile.id!),
    transaction: transaction,
  );
  if (row == null) {
    fail("That code doesn't open anything. Ask for a new one.");
  }
}

/// Safely assigns a unique random `code` and `closesAt` to any old groups
/// created before group codes existed. Safe to run on every server start.
Future<void> backfillGroups(Session session) async {
  final old = await Place.db.find(
    session,
    where: (t) =>
        t.group.equals(true) & (t.code.equals(null) | t.closesAt.equals(null)),
  );
  if (old.isEmpty) return;
  final now = DateTime.now().toUtc();
  for (final group in old) {
    var code = group.code;
    while (code == null) {
      final candidate = generateGroupCode();
      final taken = await Place.db.count(
        session,
        where: (t) => t.code.equals(candidate),
      );
      if (taken == 0) code = candidate;
    }
    var closesAt = group.closesAt;
    if (closesAt == null) {
      final lastParty = await Party.db.findFirstRow(
        session,
        where: (t) => t.placeId.equals(group.id!),
        orderBy: (t) => t.createdAt.desc(),
      );
      final base = lastParty?.createdAt ?? group.createdAt ?? now;
      closesAt = base.add(groupOpenDuration);
    }
    await Place.db.updateRow(
      session,
      group.copyWith(
        code: code,
        closesAt: closesAt,
        createdAt: group.createdAt ?? now,
      ),
    );
  }
}

/// Extends a group's closing time to at least 6 hours from now when a new party
/// is created in it.
Future<void> extendGroupClosing(
  Session session,
  Place place, {
  Transaction? transaction,
}) async {
  if (!place.group) return;
  final target = DateTime.now().toUtc().add(groupOpenDuration);
  if (place.closesAt == null || target.isAfter(place.closesAt!)) {
    await Place.db.updateRow(
      session,
      place.copyWith(closesAt: target),
      columns: (t) => [t.closesAt],
      transaction: transaction,
    );
  }
}
