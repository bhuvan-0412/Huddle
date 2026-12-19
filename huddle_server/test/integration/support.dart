import 'package:huddle_server/src/business/seed.dart';
import 'package:huddle_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

import 'test_tools/serverpod_test_tools.dart';

/// A signed-up person and the session builder that acts as them.
typedef Person = ({Profile profile, TestSessionBuilder as});

var _next = 0;

Future<Person> signUp(
  TestSessionBuilder base,
  String name, {
  Gender gender = Gender.male,
  AppLanguage language = AppLanguage.en,
}) async {
  final session = base.build();
  final id = const Uuid().v4obj();
  final profile = await Profile.db.insertRow(
    session,
    Profile(
      authUserId: id,
      phone: '+9198${(10000000 + _next++)}',
      username: 'User $name $_next',
      displayName: name,
      showUsername: false,
      gender: gender,
      language: language,
      emergencyContact: '+919111111111',
      completedAt: DateTime.now().toUtc(),
    ),
  );
  return (
    profile: profile,
    as: base.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        id.toString(),
        {},
      ),
    ),
  );
}

Future<({int placeId, Area kothaguda, Area garden, Area begumpet})> seeded(
  TestSessionBuilder base,
) async {
  final session = base.build();
  await seedPlaces(session);
  Future<Area> area(String name) async => (await Area.db.findFirstRow(
    session,
    where: (t) => t.name.equals(name),
  ))!;
  final made = await Place.db.insert(session, [
    Place(name: 'Test pickup', lat: 17.4357, lng: 78.4446),
  ], ignoreConflicts: true);
  final place =
      made.firstOrNull ??
      await Place.db.findFirstRow(
        session,
        where: (t) => t.name.equals('Test pickup'),
      );
  return (
    placeId: place!.id!,
    kothaguda: await area('Kothaguda Junction'),
    garden: await area('Botanical Garden'),
    begumpet: await area('Begumpet'),
  );
}
