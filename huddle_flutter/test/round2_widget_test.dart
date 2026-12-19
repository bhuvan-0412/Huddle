import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huddle/core/theme.dart';
import 'package:huddle/features/find/pin_map_screen.dart';
import 'package:huddle/features/home/home_screen.dart';
import 'package:huddle/features/party/go_view.dart';
import 'package:huddle/features/profile/edit_pages.dart';
import 'package:huddle/features/start/start_screen.dart';
import 'package:huddle/providers/board.dart';
import 'package:huddle/providers/places.dart';
import 'package:huddle/providers/session.dart';
import 'package:huddle_client/huddle_client.dart';

class _SignedIn extends SignedIn {
  @override
  bool build() => true;
}

void main() {
  final kothaguda = Area(
    id: 1,
    name: 'Kothaguda Junction',
    locality: 'Kondapur',
    lat: 17.4587,
    lng: 78.3639,
  );
  final charminar = Area(
    id: 2,
    name: 'Charminar',
    locality: 'Old City',
    lat: 17.3616,
    lng: 78.4747,
  );
  final pickup = Place(
    id: 1,
    name: 'Hitech City Metro',
    lat: 17.4483,
    lng: 78.3741,
    group: false,
  );
  final profile = MyProfile(
    phone: '+919000000071',
    displayName: 'Sana',
    username: 'Blue Mango 42',
    showUsername: true,
    gender: Gender.female,
    language: AppLanguage.en,
    emergencyContact: '+919111111111',
    womenOnlyPaused: false,
    complete: true,
  );

  baseOverrides({Spot? dest}) => [
    signedInProvider.overrideWith(_SignedIn.new),
    pickupProvider.overrideWith((_) async => pickup),
    areasProvider.overrideWith((_) async => [kothaguda, charminar]),
    suggestedRadiusProvider.overrideWith((_) async => 1000),
    boardProvider(1).overrideWith(() => _FakeBoardNotifier(1)),
    profileProvider.overrideWith(_FakeProfileNotifier.new),
    if (dest != null) destinationProvider.overrideWith(() => _FixedDest(dest)),
  ];

  group('A4: distance box error handling', () {
    testWidgets('Enter with 50 shows error full-width below slider row', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: baseOverrides(
            dest: (
              landmark: kothaguda,
              lat: kothaguda.lat,
              lng: kothaguda.lng,
              name: kothaguda.name,
              origin: null,
            ),
          ),
          child: MaterialApp(theme: huddleTheme(), home: const HomeScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final box = find.byType(TextField);
      await tester.enterText(box, '50');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(find.text('Choose 100 to 5000 m'), findsOneWidget);
    });

    testWidgets('focus and blur without edit keeps error absent', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: baseOverrides(
            dest: (
              landmark: kothaguda,
              lat: kothaguda.lat,
              lng: kothaguda.lng,
              name: kothaguda.name,
              origin: null,
            ),
          ),
          child: MaterialApp(theme: huddleTheme(), home: const HomeScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final box = find.byType(TextField);
      await tester.tap(box);
      await tester.pump();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();

      expect(find.text('Choose 100 to 5000 m'), findsNothing);
    });

    testWidgets('Enter with 1350 updates formatted label to 1.35 km', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: baseOverrides(
            dest: (
              landmark: kothaguda,
              lat: kothaguda.lat,
              lng: kothaguda.lng,
              name: kothaguda.name,
              origin: null,
            ),
          ),
          child: MaterialApp(theme: huddleTheme(), home: const HomeScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final box = find.byType(TextField);
      await tester.enterText(box, '1350');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(find.text('Drop me within 1.35 km'), findsOneWidget);
    });
  });

  group('E6: PinMapScreen ignores out-of-order search replies', () {
    testWidgets('slower first reply does not overwrite faster second reply', (
      tester,
    ) async {
      final first = Completer<List<PlaceResult>>();
      final second = Completer<List<PlaceResult>>();
      var call = 0;

      await tester.pumpWidget(
        ProviderScope(
          overrides: baseOverrides(),
          child: MaterialApp(
            theme: huddleTheme(),
            home: PinMapScreen(
              note: 'Note',
              landmarksOverride: const [],
              searchPlaces: (_) {
                call++;
                return call == 1 ? first.future : second.future;
              },
            ),
          ),
        ),
      );

      final field = find.byType(TextField);
      await tester.enterText(field, 'aaa');
      await tester.pump(const Duration(milliseconds: 400));

      await tester.enterText(field, 'bbb');
      await tester.pump(const Duration(milliseconds: 400));

      second.complete([
        PlaceResult(name: 'Second Place', area: 'City', lat: 17.45, lng: 78.37),
      ]);
      await tester.pump();

      first.complete([
        PlaceResult(name: 'First Place', area: 'City', lat: 17.45, lng: 78.37),
      ]);
      await tester.pump();

      expect(find.text('Second Place'), findsOneWidget);
      expect(find.text('First Place'), findsNothing);
    });
  });

  group('E8: 320 px and 200% text scale overflow checks', () {
    Future<void> pumpAt320(WidgetTester tester, Widget child) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: baseOverrides(
            dest: (
              landmark: kothaguda,
              lat: kothaguda.lat,
              lng: kothaguda.lng,
              name: kothaguda.name,
              origin: null,
            ),
          ),
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(2.0),
            ),
            child: MaterialApp(theme: huddleTheme(), home: child),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('Create party has no overflow at 320 px 200% text', (
      tester,
    ) async {
      await pumpAt320(tester, const StartScreen());
      expect(tester.takeException(), isNull);
    });

    testWidgets('Email verification page has no overflow at 320 px 200% text', (
      tester,
    ) async {
      await pumpAt320(tester, EmailVerificationPage(profile: profile));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Meet alone has no overflow at 320 px 200% text', (
      tester,
    ) async {
      final party = PartyView(
        id: 1,
        place: pickup,
        dropLabel: 'Kothaguda Junction',
        area: kothaguda,
        dropLat: kothaguda.lat,
        dropLng: kothaguda.lng,
        vehicle: VehicleType.auto,
        seats: 3,
        seatsTaken: 1,
        joinMode: JoinMode.instant,
        womenOnly: false,
        leavesAt: DateTime.now().add(const Duration(minutes: 6)),
        status: PartyStatus.going,
        openAtMeet: true,
        practice: false,
        leaderName: 'Blue Mango 42',
        leaderEmailVerified: false,
        quotedFare: 180,
      );
      final me = PublicMember(
        id: 1,
        shownName: 'Blue Mango 42',
        status: MemberStatus.joined,
        etaAt: DateTime.now(),
        isLeader: true,
        isMe: true,
        isPayer: true,
        rides: 0,
        noShows: 0,
        unpaidRides: 0,
        unpaidHere: false,
        practice: false,
        emailVerified: false,
      );
      await pumpAt320(
        tester,
        GoView(
          detail: PartyDetail(
            party: party,
            me: me,
            members: [me],
            requests: const [],
            colorIndex: 0,
            share: 180,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}

class _FakeProfileNotifier extends ProfileNotifier {
  @override
  Future<MyProfile> build() async => MyProfile(
    phone: '+919000000071',
    displayName: 'Sana',
    username: 'Blue Mango 42',
    showUsername: true,
    gender: Gender.female,
    language: AppLanguage.en,
    emergencyContact: '+919111111111',
    womenOnlyPaused: false,
    complete: true,
  );
}

class _FakeBoardNotifier extends BoardNotifier {
  _FakeBoardNotifier(super.placeId);
  @override
  Future<Board> build() async => (parties: const <PartyView>[], watching: 1);
}

class _FixedDest extends Destination {
  _FixedDest(this._spot);
  final Spot _spot;
  @override
  Spot? build() => _spot;
}
