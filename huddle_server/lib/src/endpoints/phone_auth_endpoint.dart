import 'dart:math';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../business/errors.dart';
import '../business/usernames.dart';
import '../generated/protocol.dart';

/// Simple sliding-window limiter for wrong sign-in code attempts.
class LoginRateLimiter {
  LoginRateLimiter({
    this.maxPerPhone = 5,
    this.maxPerAddress = 20,
    this.window = const Duration(minutes: 10),
  });

  final int maxPerPhone;
  final int maxPerAddress;
  final Duration window;
  final _byPhone = <String, List<DateTime>>{};
  final _byAddress = <String, List<DateTime>>{};

  void _prune(Map<String, List<DateTime>> store, String key, DateTime now) {
    final list = store[key];
    if (list == null) return;
    final cutoff = now.subtract(window);
    list.removeWhere((t) => t.isBefore(cutoff));
    if (list.isEmpty) store.remove(key);
  }

  bool isBlocked(String phone, String? address, {DateTime? now}) {
    final ts = now ?? DateTime.now().toUtc();
    _prune(_byPhone, phone, ts);
    if ((_byPhone[phone]?.length ?? 0) >= maxPerPhone) return true;
    if (address != null && address.isNotEmpty) {
      _prune(_byAddress, address, ts);
      if ((_byAddress[address]?.length ?? 0) >= maxPerAddress) return true;
    }
    return false;
  }

  void recordFailure(String phone, String? address, {DateTime? now}) {
    final ts = now ?? DateTime.now().toUtc();
    _byPhone.putIfAbsent(phone, () => []).add(ts);
    if (address != null && address.isNotEmpty) {
      _byAddress.putIfAbsent(address, () => []).add(ts);
    }
  }

  void recordSuccess(String phone) {
    _byPhone.remove(phone);
  }
}

/// Phone sign-in. Named `phoneAuth` because `client.auth` is Serverpod's own
/// session manager.
///
/// HACKATHON ONLY: no SMS is sent and every number accepts the demo code, so a
/// phone number proves nothing about who is signing in. Replace before launch.
class PhoneAuthEndpoint extends Endpoint {
  static final _random = Random.secure();
  static final _limiter = LoginRateLimiter();

  /// Returns the configured demo login code. In production, refuses to sign in
  /// if `demoLoginCode` is missing instead of falling back to `1234`.
  static String resolveDemoCode({
    required String runMode,
    required String? configured,
  }) {
    final trimmed = configured?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    if (runMode == 'production') {
      fail('Sign-in is not configured yet. Please try again later.');
    }
    return '1234';
  }

  String _demoCode(Session session) => resolveDemoCode(
    runMode: session.serverpod.runMode,
    configured: session.serverpod.getPassword('demoLoginCode'),
  );

  String? _remoteAddress(Session session) => session.request?.remoteInfo;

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

  /// Checks the number and that sign-in is configured.
  Future<void> requestCode(Session session, String phone) async {
    _demoCode(session);
    _normalise(phone);
  }

  Future<AuthSuccess> verifyCode(
    Session session,
    String phone,
    String code,
  ) async {
    final expected = _demoCode(session);
    final number = _normalise(phone);
    final address = _remoteAddress(session);
    if (_limiter.isBlocked(number, address)) {
      fail('Too many wrong tries. Wait 10 minutes and try again.');
    }
    if (code.trim() != expected) {
      _limiter.recordFailure(number, address);
      fail("That code isn't right. Check it and try again.");
    }
    _limiter.recordSuccess(number);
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
