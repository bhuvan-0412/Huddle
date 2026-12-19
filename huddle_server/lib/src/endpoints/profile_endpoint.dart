import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../business/access.dart';
import '../business/email_sender.dart';
import '../business/email_verify.dart';
import '../business/errors.dart';
import '../business/history.dart';
import '../business/live.dart';
import '../business/party_rules.dart';
import '../business/usernames.dart';
import '../business/views.dart';
import '../generated/protocol.dart';

/// The signed-in user's own profile.
class ProfileEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static final _random = Random.secure();

  Future<MyProfile> get(Session session) async =>
      myProfileView(await callerProfile(session));

  /// The caller's live public preview with their real ride history counts.
  Future<PublicMember> preview(Session session) async {
    final profile = await requireProfile(session);
    final histories = await historiesOf(session, {profile.id!});
    final h = histories[profile.id!];
    return PublicMember(
      id: 0,
      shownName: profile.shownName,
      status: MemberStatus.joined,
      etaAt: DateTime.now().toUtc(),
      isLeader: false,
      isMe: true,
      isPayer: false,
      rides: h?.rides ?? 0,
      noShows: h?.noShows ?? 0,
      unpaidRides: h?.unpaid ?? 0,
      unpaidHere: false,
      practice: false,
      emailVerified: profile.verifiedEmail != null,
    );
  }

  /// Validates and cleans a real display name.
  String _cleanName(String raw, {bool required = false}) {
    final name = raw.trim();
    if (required && name.isEmpty) fail('Enter your name.');
    if (name.length > 30) fail('Use a name of 30 letters or fewer.');
    return name;
  }

  /// Validates and normalises an Indian mobile number to E.164 (`+91...`).
  String _cleanContact(String raw) {
    var contact = raw.replaceAll(RegExp(r'\D'), '');
    if (contact.length == 12 && contact.startsWith('91')) {
      contact = contact.substring(2);
    }
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(contact)) {
      fail('Enter a 10-digit mobile number for your emergency contact.');
    }
    return '+91$contact';
  }

  /// Returns the caller's active party, if any.
  Future<Party?> _activePartyOf(Session session, int profileId) async {
    await closeAbandoned(session, profileId);
    final mine = await PartyMember.db.find(
      session,
      where: (t) =>
          t.profileId.equals(profileId) &
          t.status.inSet({MemberStatus.requested, ...seated}),
    );
    if (mine.isEmpty) return null;
    return Party.db.findFirstRow(
      session,
      where: (t) =>
          t.id.inSet({for (final m in mine) m.partyId}) &
          t.status.inSet(activeParty),
    );
  }

  /// Finishes sign-up only. Once completed, use the individual update methods.
  Future<MyProfile> save(
    Session session, {
    required String displayName,
    required bool showUsername,
    required Gender gender,
    required AppLanguage language,
    required String emergencyContact,
  }) async {
    final profile = await callerProfile(session);
    if (profile.completedAt != null) {
      fail('Change this from your profile.');
    }
    final name = _cleanName(displayName, required: !showUsername);
    final contact = _cleanContact(emergencyContact);
    final saved = await Profile.db.updateRow(
      session,
      profile.copyWith(
        displayName: name,
        showUsername: showUsername,
        gender: gender,
        language: language,
        emergencyContact: contact,
        completedAt: DateTime.now().toUtc(),
      ),
    );
    return myProfileView(saved);
  }

  /// Updates private details: name, gender, and/or language. Only touches the
  /// fields passed in.
  Future<MyProfile> updateDetails(
    Session session, {
    String? displayName,
    Gender? gender,
    AppLanguage? language,
  }) async {
    final profile = await requireProfile(session);
    var nextName = profile.displayName;
    var nameChanged = false;
    if (displayName != null) {
      nextName = _cleanName(displayName, required: !profile.showUsername);
      nameChanged = nextName != profile.displayName;
    }
    var nextGender = profile.gender;
    if (gender != null && gender != profile.gender) {
      final active = await _activePartyOf(session, profile.id!);
      if (active != null) {
        fail('Finish your ride before changing gender.');
      }
      nextGender = gender;
    }
    final nextLanguage = language ?? profile.language;
    final saved = await Profile.db.updateRow(
      session,
      profile.copyWith(
        displayName: nextName,
        gender: nextGender,
        language: nextLanguage,
      ),
      columns: (t) => [t.displayName, t.gender, t.language],
    );
    if (nameChanged && !profile.showUsername) {
      final active = await _activePartyOf(session, profile.id!);
      if (active != null) {
        await broadcast(session, active, PartyEventType.profileUpdated);
      }
    }
    return myProfileView(saved);
  }

  /// Changes whether other riders see the generated nickname or real name.
  /// Broadcasts to the caller's active party when changed.
  Future<MyProfile> updateShownName(
    Session session, {
    required bool showUsername,
    String? displayName,
  }) async {
    final profile = await requireProfile(session);
    final nextName = displayName != null
        ? _cleanName(displayName, required: !showUsername)
        : _cleanName(profile.displayName, required: !showUsername);
    final saved = await Profile.db.updateRow(
      session,
      profile.copyWith(showUsername: showUsername, displayName: nextName),
      columns: (t) => [t.showUsername, t.displayName],
    );
    final active = await _activePartyOf(session, profile.id!);
    if (active != null) {
      await broadcast(session, active, PartyEventType.profileUpdated);
    }
    return myProfileView(saved);
  }

  /// Updates only the caller's emergency contact.
  Future<MyProfile> updateEmergencyContact(
    Session session, {
    required String emergencyContact,
  }) async {
    final profile = await requireProfile(session);
    final contact = _cleanContact(emergencyContact);
    final saved = await Profile.db.updateRow(
      session,
      profile.copyWith(emergencyContact: contact),
      columns: (t) => [t.emergencyContact],
    );
    return myProfileView(saved);
  }

  /// Generates a new nickname while keeping the same track record.
  /// Refused while in an active party.
  Future<MyProfile> newNickname(Session session) async {
    final profile = await requireProfile(session);
    final active = await _activePartyOf(session, profile.id!);
    if (active != null) {
      fail('Finish your ride first.');
    }
    for (var attempt = 0; attempt < 8; attempt++) {
      final candidate = generateUsername(_random);
      if (candidate == profile.username) continue;
      final exists = await Profile.db.count(
        session,
        where: (t) => t.username.equals(candidate),
      );
      if (exists > 0) continue;
      final saved = await Profile.db.updateRow(
        session,
        profile.copyWith(username: candidate),
        columns: (t) => [t.username],
      );
      return myProfileView(saved);
    }
    fail('Could not generate a new nickname. Try again.');
  }

  /// Starts college or work email verification. Returns true if running in
  /// demo mode (development/test without a configured [EmailSender]), false if
  /// a real email was sent.
  Future<bool> requestEmailCode(Session session, String email) async {
    final profile = await requireProfile(session);
    final clean = normaliseWorkEmail(email);
    final sender = EmailSender.of(session);
    final demo = sender == null;
    if (demo && !isDemoRunMode(session)) {
      fail("Email checks aren't switched on yet.");
    }
    final secret = emailCodeSecret(session);
    final code = demo ? demoEmailCode : generateEmailCode(_random);
    final hash = hashEmailCode(secret: secret, email: clean, code: code);

    final error = await session.db.transaction((tx) async {
      // Lock the caller's profile row to serialise concurrent requests.
      await Profile.db.lockRows(
        session,
        where: (t) => t.id.equals(profile.id!),
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      final now = DateTime.now().toUtc();
      final dayAgo = now.subtract(const Duration(hours: 24));
      await EmailCheck.db.deleteWhere(
        session,
        where: (t) => t.profileId.equals(profile.id!) & (t.createdAt < dayAgo),
        transaction: tx,
      );
      final recent = await EmailCheck.db.find(
        session,
        where: (t) => t.profileId.equals(profile.id!),
        orderBy: (t) => t.createdAt.desc(),
        transaction: tx,
      );
      if (recent.isNotEmpty &&
          now.difference(recent.first.createdAt) < emailResendCooldown) {
        return 'Wait a minute before asking for another code.';
      }
      if (recent.length >= emailDailyLimit) {
        return 'You have tried too many times today. Try again tomorrow.';
      }
      await EmailCheck.db.insertRow(
        session,
        EmailCheck(
          profileId: profile.id!,
          email: clean,
          codeHash: hash,
          expiresAt: now.add(emailCodeTtl),
          attempts: 0,
          createdAt: now,
        ),
        transaction: tx,
      );
      return null;
    });
    if (error != null) fail(error);

    if (sender != null) {
      await sender.sendCode(to: clean, code: code, expiresIn: emailCodeTtl);
    }
    return demo;
  }

  /// Checks a 6-digit email verification code and awards the Email verified
  /// badge on success. Refuses duplicate emails only after the code is valid.
  Future<MyProfile> verifyEmailCode(
    Session session,
    String email,
    String code,
  ) async {
    final profile = await requireProfile(session);
    final clean = normaliseWorkEmail(email);
    final sender = EmailSender.of(session);
    if (sender == null && !isDemoRunMode(session)) {
      fail("Email checks aren't switched on yet.");
    }
    final secret = emailCodeSecret(session);
    final expected = hashEmailCode(
      secret: secret,
      email: clean,
      code: code.trim(),
    );

    // Return an error string rather than throwing inside the transaction so
    // failed attempt increments always commit.
    final result = await session.db
        .transaction((tx) async {
          final locked = await EmailCheck.db.findFirstRow(
            session,
            where: (t) =>
                t.profileId.equals(profile.id!) & t.email.equals(clean),
            orderBy: (t) => t.createdAt.desc(),
            lockMode: LockMode.forUpdate,
            transaction: tx,
          );
          if (locked == null) {
            return (saved: null, error: 'Ask for a code first.');
          }
          final now = DateTime.now().toUtc();
          if (locked.codeHash.isEmpty || now.isAfter(locked.expiresAt)) {
            await EmailCheck.db.updateRow(
              session,
              locked.copyWith(
                codeHash: '',
                expiresAt: now.subtract(const Duration(seconds: 1)),
              ),
              columns: (t) => [t.codeHash, t.expiresAt],
              transaction: tx,
            );
            return (
              saved: null,
              error: 'That code expired. Ask for a new one.',
            );
          }
          if (locked.attempts >= emailMaxAttempts) {
            return (
              saved: null,
              error: 'Too many wrong tries. Ask for a new code.',
            );
          }
          if (!hashesEqual(expected, locked.codeHash)) {
            final nextAttempts = locked.attempts + 1;
            await EmailCheck.db.updateRow(
              session,
              locked.copyWith(attempts: nextAttempts),
              columns: (t) => [t.attempts],
              transaction: tx,
            );
            final left = emailMaxAttempts - nextAttempts;
            if (left <= 0) {
              return (
                saved: null,
                error: 'Too many wrong tries. Ask for a new code.',
              );
            }
            return (
              saved: null,
              error:
                  "That code isn't right. $left ${left == 1 ? 'try' : 'tries'} left.",
            );
          }

          // Mark used instead of deleting so cooldown and daily limit still count it.
          await EmailCheck.db.updateRow(
            session,
            locked.copyWith(
              codeHash: '',
              expiresAt: now.subtract(const Duration(seconds: 1)),
            ),
            columns: (t) => [t.codeHash, t.expiresAt],
            transaction: tx,
          );

          final taken = await Profile.db.findFirstRow(
            session,
            where: (t) =>
                t.verifiedEmail.equals(clean) & t.id.notEquals(profile.id!),
            transaction: tx,
          );
          if (taken != null) {
            return (
              saved: null,
              error: 'That email is already verified on another account.',
            );
          }

          final currentProfile = (await Profile.db.findById(
            session,
            profile.id!,
            transaction: tx,
          ))!;
          final saved = await Profile.db.updateRow(
            session,
            currentProfile.copyWith(verifiedEmail: clean, emailVerifiedAt: now),
            columns: (t) => [t.verifiedEmail, t.emailVerifiedAt],
            transaction: tx,
          );
          return (saved: saved, error: null);
        })
        .catchError((Object error) {
          final text = error.toString().toLowerCase();
          if (text.contains('unique') ||
              text.contains('23505') ||
              text.contains('verifiedemail')) {
            return (
              saved: null,
              error: 'That email is already verified on another account.',
            );
          }
          throw error;
        });

    if (result.error != null) fail(result.error!);
    final active = await _activePartyOf(session, profile.id!);
    if (active != null) {
      await broadcast(session, active, PartyEventType.profileUpdated);
    }
    return myProfileView(result.saved!);
  }

  /// Removes the caller's verified email and badge.
  Future<MyProfile> removeEmail(Session session) async {
    final profile = await requireProfile(session);
    final saved = await Profile.db.updateRow(
      session,
      profile.copyWith(verifiedEmail: null, emailVerifiedAt: null),
      columns: (t) => [t.verifiedEmail, t.emailVerifiedAt],
    );
    final active = await _activePartyOf(session, profile.id!);
    if (active != null) {
      await broadcast(session, active, PartyEventType.profileUpdated);
    }
    return myProfileView(saved);
  }
}
