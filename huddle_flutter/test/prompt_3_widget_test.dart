import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huddle/core/theme.dart';
import 'package:huddle/features/group/group_screen.dart';
import 'package:huddle/features/home/home_screen.dart';
import 'package:huddle/features/party/go_view.dart';
import 'package:huddle/features/party/spot_screen.dart';
import 'package:huddle/providers/board.dart';
import 'package:huddle/providers/party.dart';
import 'package:huddle/providers/places.dart';
import 'package:huddle/providers/session.dart';
import 'package:huddle/widgets/board_row.dart';
import 'package:huddle_client/huddle_client.dart';

class _SignedIn extends SignedIn {
  @override
  bool build() => true;
}

class _FixedProfile extends ProfileNotifier {
  @override
  Future<MyProfile> build() async => MyProfile(
    phone: '+919999999999',
    displayName: 'Sana',
    username: 'sana',
    showUsername: false,
    gender: Gender.female,
    language: AppLanguage.en,
    emergencyContact: '',
    womenOnlyPaused: false,
    complete: true,
  );
}

class _FixedBoard extends BoardNotifier {
  _FixedBoard(this.watching) : super(1);

  final int watching;

  @override
  Future<Board> build() async =>
      (parties: const <PartyView>[], watching: watching);
}

class _NullParty extends PartyNotifier {
  @override
  Future<PartyDetail?> build() async => null;
}

final _place = Place(id: 1, name: 'Koti', lat: 17.385, lng: 78.4867);

PartyDetail _makeDetail() {
  final now = DateTime.utc(2026, 12, 20, 10);
  final me = PublicMember(
    id: 1,
    shownName: 'Sana',
    status: MemberStatus.joined,
    etaAt: now,
    isLeader: false,
    isMe: true,
    isPayer: false,
    rides: 1,
    noShows: 0,
    unpaidRides: 0,
    unpaidHere: false,
    practice: false,
    emailVerified: false,
  );
  return PartyDetail(
    party: PartyView(
      id: 10,
      place: _place,
      dropLabel: 'Hitech City',
      vehicle: VehicleType.cab,
      seats: 4,
      seatsTaken: 2,
      joinMode: JoinMode.instant,
      womenOnly: false,
      leavesAt: now.add(const Duration(minutes: 10)),
      status: PartyStatus.going,
      openAtMeet: false,
      practice: false,
      leaderName: 'Ravi',
      leaderEmailVerified: false,
      quotedFare: 200,
    ),
    me: me,
    members: [me],
    requests: const [],
    colorIndex: 0,
    share: 100,
  );
}

void main() {
  testWidgets('BoardRow shows pickup name and distance when nearby', (
    tester,
  ) async {
    final party = _makeDetail().party.copyWith(pickupDistanceM: 400);
    await tester.pumpWidget(
      MaterialApp(
        theme: huddleTheme(),
        home: Scaffold(body: BoardRow(party: party)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Koti, 400 m away'), findsOneWidget);
  });

  testWidgets('GroupScreen shows This group has ended when closed', (
    tester,
  ) async {
    final closed = Place(
      id: 5,
      name: 'Old Class',
      lat: 17.44,
      lng: 78.38,
      group: true,
      code: 'ABCDEFGH',
      closesAt: DateTime.now().toUtc().subtract(const Duration(minutes: 5)),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          boardProvider(5).overrideWith(() => _FixedBoard(1)),
          joinLinkProvider(
            5,
          ).overrideWith((_) async => 'https://example.com/?group=ABCDEFGH'),
        ],
        child: MaterialApp(
          theme: huddleTheme(),
          home: GroupScreen(group: closed),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('This group has ended'), findsOneWidget);
  });

  testWidgets(
    'Home shows Use my location and Join a group before pickup, and count after',
    (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('no-pickup'),
          overrides: [
            signedInProvider.overrideWith(_SignedIn.new),
            profileProvider.overrideWith(_FixedProfile.new),
            pickupProvider.overrideWith((_) async => null),
            partyProvider.overrideWith(_NullParty.new),
            suggestedRadiusProvider.overrideWith((_) async => 1000),
            areasProvider.overrideWith((_) async => const <Area>[]),
          ],
          child: MaterialApp(
            theme: huddleTheme(),
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Use my location'), findsWidgets);
      expect(find.text('Join a group'), findsOneWidget);

      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('with-pickup'),
          overrides: [
            signedInProvider.overrideWith(_SignedIn.new),
            profileProvider.overrideWith(_FixedProfile.new),
            pickupProvider.overrideWith((_) async => _place),
            boardProvider(1).overrideWith(() => _FixedBoard(3)),
            partyProvider.overrideWith(_NullParty.new),
            suggestedRadiusProvider.overrideWith((_) async => 1000),
            areasProvider.overrideWith((_) async => const <Area>[]),
          ],
          child: MaterialApp(
            theme: huddleTheme(),
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('3 people here now'), findsOneWidget);
    },
  );

  testWidgets(
    'GoView shows Open in Maps and far check-in warns with distance',
    (
      tester,
    ) async {
      final detail = _makeDetail();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pickupDistanceReaderProvider.overrideWithValue((_) async => 1200),
            torchAvailableProvider.overrideWith((_) async => false),
          ],
          child: MaterialApp(
            theme: huddleTheme(),
            home: GoView(detail: detail),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Open in Maps'), findsOneWidget);

      await tester.tap(find.text("I'm here, and ₹100 is fine"));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('You look 1.2 km away'), findsOneWidget);
      expect(find.text("I'm here anyway"), findsOneWidget);
    },
  );

  testWidgets(
    'checkInWithLocation allows check-in when location is unavailable',
    (
      tester,
    ) async {
      final detail = _makeDetail();
      var calledDialog = false;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pickupDistanceReaderProvider.overrideWithValue((_) async => null),
            torchAvailableProvider.overrideWith((_) async => false),
          ],
          child: MaterialApp(
            theme: huddleTheme(),
            home: Consumer(
              builder: (context, ref, _) => Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    try {
                      await checkInWithLocation(context, ref, detail);
                    } catch (_) {
                      // Expected: no real server client in widget test.
                    }
                    calledDialog =
                        context.mounted &&
                        find.text("I'm here anyway").evaluate().isNotEmpty;
                  },
                  child: const Text('Check in'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Check in'));
      await tester.pumpAndSettle();
      expect(calledDialog, isFalse);
    },
  );
}
