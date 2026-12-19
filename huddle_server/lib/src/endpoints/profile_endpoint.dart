import 'package:serverpod/serverpod.dart';

import '../business/access.dart';
import '../business/errors.dart';
import '../business/views.dart';
import '../generated/protocol.dart';

/// The signed-in user's own profile.
class ProfileEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<MyProfile> get(Session session) async =>
      myProfileView(await callerProfile(session));

  Future<MyProfile> save(
    Session session, {
    required String displayName,
    required bool showUsername,
    required Gender gender,
    required AppLanguage language,
    required String emergencyContact,
  }) async {
    final profile = await callerProfile(session);
    final name = displayName.trim();
    if (!showUsername && name.isEmpty) fail('Enter your name.');
    if (name.length > 30) fail('Use a name of 30 letters or fewer.');
    var contact = emergencyContact.replaceAll(RegExp(r'\D'), '');
    if (contact.length == 12 && contact.startsWith('91')) {
      contact = contact.substring(2);
    }
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(contact)) {
      fail('Enter a 10-digit mobile number for your emergency contact.');
    }
    final saved = await Profile.db.updateRow(
      session,
      profile.copyWith(
        displayName: name,
        showUsername: showUsername,
        gender: gender,
        language: language,
        emergencyContact: '+91$contact',
        completedAt: profile.completedAt ?? DateTime.now().toUtc(),
      ),
    );
    return myProfileView(saved);
  }
}
