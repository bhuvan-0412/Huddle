import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import 'errors.dart';

/// The caller's profile, which may still be incomplete.
Future<Profile> callerProfile(Session session) async {
  final authUserId = session.authenticated?.authUserId;
  final profile = authUserId == null
      ? null
      : await Profile.db.findFirstRow(
          session,
          where: (t) => t.authUserId.equals(authUserId),
        );
  return profile ?? fail('Please sign in again.');
}

/// The caller's profile, refusing anyone who has not finished sign-up.
Future<Profile> requireProfile(Session session) async {
  final profile = await callerProfile(session);
  if (profile.completedAt == null) fail('Please finish signing up first.');
  return profile;
}

extension ShownName on Profile {
  String get shownName => showUsername ? username : displayName;
}

extension SeatName on PartyMember {
  /// The person in the seat, who may not be the one who booked it.
  String seatName(Profile booker) => riderName ?? booker.shownName;
}
