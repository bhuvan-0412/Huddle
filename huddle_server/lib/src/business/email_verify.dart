import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:serverpod/serverpod.dart';

import 'errors.dart';

/// Demo code accepted only in `development` and `test` run modes when no
/// [EmailSender] is configured.
const demoEmailCode = '123456';

/// Lifetime of an email verification code.
const emailCodeTtl = Duration(minutes: 10);

/// Minimum gap between sending two codes to the same account.
const emailResendCooldown = Duration(seconds: 60);

/// Maximum sends allowed per account per 24 hours.
const emailDailyLimit = 5;

/// Maximum wrong attempts before a code is locked out.
const emailMaxAttempts = 5;

/// Free consumer email domains that cannot be used for the Email verified badge.
const _freeDomains = {
  'gmail.com',
  'googlemail.com',
  'yahoo.com',
  'yahoo.co.in',
  'yahoo.in',
  'ymail.com',
  'outlook.com',
  'outlook.in',
  'hotmail.com',
  'hotmail.co.in',
  'live.com',
  'live.in',
  'msn.com',
  'icloud.com',
  'me.com',
  'mac.com',
  'proton.me',
  'protonmail.com',
  'protonmail.ch',
  'rediffmail.com',
  'rediff.com',
  'aol.com',
  'mail.com',
  'gmx.com',
  'gmx.net',
  'zoho.com',
  'yandex.com',
  'tutanota.com',
  'tuta.com',
  'fastmail.com',
  'hey.com',
};

/// Normalises and validates a college or work email address.
String normaliseWorkEmail(String raw) {
  final email = raw.trim().toLowerCase();
  final match = RegExp(r'^[^@\s]+@([a-z0-9-]+(?:\.[a-z0-9-]+)+)$').firstMatch(
    email,
  );
  if (match == null || email.length > 254) {
    fail('Enter a valid email address.');
  }
  final domain = match.group(1)!;
  if (_freeDomains.contains(domain)) {
    fail('Use your college or work email.');
  }
  return email;
}

/// Generates a 6-digit numeric code using [Random.secure].
String generateEmailCode([Random? random]) {
  final rng = random ?? Random.secure();
  return rng.nextInt(1000000).toString().padLeft(6, '0');
}

/// Computes an HMAC-SHA256 hash of [code] bound to [email] and the server
/// secret so codes are never stored in plain text.
String hashEmailCode({
  required String secret,
  required String email,
  required String code,
}) {
  final hmac = Hmac(sha256, utf8.encode(secret));
  return hmac.convert(utf8.encode('$email:$code')).toString();
}

/// Reads the server secret used for hashing email codes. Allows a local
/// fallback in `development` and `test` only; refuses everywhere else.
String emailCodeSecret(Session session, {String? runMode}) {
  final configured =
      session.serverpod.getPassword('emailCodeSecret') ??
      session.serverpod.getPassword('serviceSecret');
  if (configured != null && configured.isNotEmpty) return configured;
  if (isDemoRunMode(session, runMode: runMode)) {
    return 'huddle-dev-email-secret';
  }
  fail("Email checks aren't switched on yet.");
}

/// Lets a test see what a live server does. It can only turn demo codes off.
bool demoCodesOffForTest = false;

/// True only in `development` and `test` run modes.
bool isDemoRunMode(Session session, {String? runMode}) {
  if (demoCodesOffForTest) return false;
  final mode = runMode ?? session.serverpod.runMode;
  return mode == 'development' || mode == 'test';
}

/// Constant-time string comparison for hashes.
bool hashesEqual(String a, String b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return diff == 0;
}
