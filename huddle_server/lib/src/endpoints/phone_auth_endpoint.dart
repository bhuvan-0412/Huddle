import 'dart:math';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../business/errors.dart';
import '../business/usernames.dart';
import '../generated/protocol.dart';

/// Phone sign-in. Named `phoneAuth` because `client.auth` is Serverpod's own
/// session manager.
///
/// HACKATHON ONLY: no SMS is sent and every number accepts the demo code, so a
/// phone number proves nothing about who is signing in. Replace before launch.
class PhoneAuthEndpoint extends Endpoint {
  static final _random = Random.secure();

  String _demoCode(Session session) =>
      session.serverpod.getPassword('demoLoginCode') ?? '1234';

  /// Accepts Indian mobile numbers with or without the country code.
  static String _normalise(String phone) {
    var digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12 && digits.startsWith('91')) {
      digits = digits.substring(2);
    }
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
      fail('Enter a 10-digit Indian mobile number.');
    }
    return '+91$digits';
  }

  /// Checks the number. A real SMS would be sent from here.
  Future<void> requestCode(Session session, String phone) async {
    _normalise(phone);
  }

  Future<AuthSuccess> verifyCode(
    Session session,
    String phone,
    String code,
  ) async {
    final number = _normalise(phone);
    if (code.trim() != _demoCode(session)) {
      fail("That code isn't right. Check it and try again.");
    }
    final profile =
        await Profile.db.findFirstRow(
          session,
          where: (t) => t.phone.equals(number),
        ) ??
        await _create(session, number);
    return AuthServices.instance.tokenManager.issueToken(
      session,
      authUserId: profile.authUserId,
      method: 'phone',
    );
  }

  Future<Profile> _create(Session session, String number) =>
      session.db.transaction((tx) async {
        final user = await AuthServices.instance.authUsers.create(
          session,
          transaction: tx,
        );
        // Generated usernames can collide, so try a few.
        for (var attempt = 0; attempt < 8; attempt++) {
          final inserted = await Profile.db.insert(
            session,
            [
              Profile(
                authUserId: user.id,
                phone: number,
                username: generateUsername(_random),
              ),
            ],
            transaction: tx,
            ignoreConflicts: true,
          );
          if (inserted.isNotEmpty) return inserted.first;
        }
        return fail('Could not create your account. Please try again.');
      });
}
