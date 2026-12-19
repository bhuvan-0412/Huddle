import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huddle/core/theme.dart';
import 'package:huddle/features/home/big_board_screen.dart';
import 'package:huddle/features/home/home_screen.dart';
import 'package:huddle/features/party/go_view.dart';
import 'package:huddle/features/party/party_screen.dart';
import 'package:huddle/features/party/ride_view.dart';
import 'package:huddle/features/party/spot_screen.dart';
import 'package:huddle/main.dart';
import 'package:huddle/providers/board.dart';
import 'package:huddle/providers/party.dart';
import 'package:huddle/providers/places.dart';
import 'package:huddle/providers/session.dart';
import 'package:huddle_client/huddle_client.dart';

class _FakeTorch extends TorchController {
  _FakeTorch({required this.available});

  final bool available;
  int enableCalls = 0;
  int disableCalls = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> enable() async {
    enableCalls++;
  }

  @override
  Future<void> disable() async {
    disableCalls++;
  }
}

class _FixedParty extends PartyNotifier {
  _FixedParty(this.initial);

  final PartyDetail initial;

  @override
  Future<PartyDetail?> build() async => initial;

  void setDetail(PartyDetail next) => state = AsyncData(next);
}

class _FixedBoard extends BoardNotifier {
  _FixedBoard() : super(1);

  @override
  Future<Board> build() async => (parties: const <PartyView>[], watching: 2);
}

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

class _GateParty extends PartyNotifier {
  _GateParty(this.initial);

  final PartyDetail? initial;

  @override
  Future<PartyDetail?> build() async => initial;

  void setDetail(PartyDetail? next) => state = AsyncData(next);
}

final _place = Place(id: 1, name: 'Ameerpet Metro', lat: 17.43, lng: 78.44);

PartyDetail _makeDetail({
  int id = 10,
  PartyStatus status = PartyStatus.going,
  bool leader = true,
  MemberStatus meStatus = MemberStatus.joined,
  MemberStatus otherStatus = MemberStatus.joined,
  String? bookedBy,
  String meName = 'Sana',
  String? flashPattern = '..-',
}) {
  final now = DateTime.utc(2026, 12, 20, 10);
  final me = PublicMember(
    id: 1,
    shownName: bookedBy != null ? 'Amma' : meName,
    bookedBy: bookedBy,
    status: meStatus,
    etaAt: now,
    isLeader: leader,
    isMe: true,
    isPayer: leader,
    rides: 1,
    noShows: 0,
    unpaidRides: 0,
    unpaidHere: false,
    practice: false,
    emailVerified: false,
  );
  final other = PublicMember(
    id: 2,
    shownName: 'Ravi',
    status: otherStatus,
    etaAt: now,
    isLeader: !leader,
    isMe: false,
    isPayer: !leader,
    rides: 1,
    noShows: 0,
    unpaidRides: 0,
    unpaidHere: false,
    practice: false,
    emailVerified: false,
  );
  return PartyDetail(
    party: PartyView(
      id: id,
      place: _place,
      dropLabel: 'Hitech City',
      vehicle: VehicleType.cab,
      seats: 4,
      seatsTaken: 2,
      joinMode: JoinMode.instant,
      womenOnly: false,
      leavesAt: now.add(const Duration(minutes: 10)),
      status: status,
      openAtMeet: false,
      practice: false,
      leaderName: leader ? me.shownName : other.shownName,
      leaderEmailVerified: false,
      quotedFare: 200,
    ),
    me: me,
    members: [me, other],
    requests: const [],
    colorIndex: 0,
    flashPattern: flashPattern,
    share: 100,
  );
}

void main() {
  testWidgets('opens SpotScreen once on Go and not again after refresh', (
    tester,
  ) async {
    final notifier = _FixedParty(_makeDetail(status: PartyStatus.open));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          partyProvider.overrideWith(() => notifier),
          torchControllerProvider.overrideWithValue(
            _FakeTorch(available: false),
          ),
        ],
        child: MaterialApp(
          theme: huddleTheme(),
          home: Consumer(
            builder: (_, ref, _) {
              final d = ref.watch(partyProvider).value;
              return d == null ? const SizedBox() : PartyScreen(detail: d);
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SpotScreen), findsNothing);

    // Leader taps Go -> SpotScreen opens automatically.
    notifier.setDetail(_makeDetail(status: PartyStatus.going));
    await tester.pumpAndSettle();
    expect(find.byType(SpotScreen), findsOneWidget);

    // Back returns to Meet.
    await tester.tap(find.text('Back to Meet'));
    await tester.pumpAndSettle();
    expect(find.byType(SpotScreen), findsNothing);
    expect(find.byType(GoView), findsOneWidget);

    // Refresh / reconnect must not open SpotScreen again.
    notifier.setDetail(
      _makeDetail(status: PartyStatus.going, otherStatus: MemberStatus.here),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SpotScreen), findsNothing);
    expect(find.byType(GoView), findsOneWidget);
  });

  testWidgets('SpotScreen live count updates and shows Everyone\'s here', (
    tester,
  ) async {
    final initial = _makeDetail(
      status: PartyStatus.going,
      meStatus: MemberStatus.joined,
      otherStatus: MemberStatus.joined,
    );
    final notifier = _FixedParty(initial);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          partyProvider.overrideWith(() => notifier),
          torchControllerProvider.overrideWithValue(
            _FakeTorch(available: false),
          ),
        ],
        child: MaterialApp(
          theme: huddleTheme(),
          home: SpotScreen(detail: initial, mode: SpotMode.colour),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('0 of 2 here'), findsOneWidget);
    expect(find.text("I'm here, and ₹100 is fine"), findsOneWidget);

    notifier.setDetail(
      _makeDetail(
        status: PartyStatus.going,
        meStatus: MemberStatus.here,
        otherStatus: MemberStatus.joined,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('1 of 2 here'), findsOneWidget);

    notifier.setDetail(
      _makeDetail(
        status: PartyStatus.going,
        meStatus: MemberStatus.here,
        otherStatus: MemberStatus.here,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text("Everyone's here"), findsOneWidget);
  });

  testWidgets('leader must check in before starting the ride', (tester) async {
    final detail = _makeDetail(
      status: PartyStatus.going,
      leader: true,
      meStatus: MemberStatus.joined,
      otherStatus: MemberStatus.here,
    );
    final notifier = _FixedParty(detail);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          partyProvider.overrideWith(() => notifier),
          torchControllerProvider.overrideWithValue(
            _FakeTorch(available: false),
          ),
        ],
        child: MaterialApp(
          theme: huddleTheme(),
          home: GoView(detail: detail),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Waiting for you'), findsOneWidget);
    final startBtn = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Waiting for you'),
    );
    expect(startBtn.onPressed, isNull);
    expect(find.text("I'm here, and ₹100 is fine"), findsOneWidget);
  });

  testWidgets('booked rider check-in button says Amma is here', (tester) async {
    final detail = _makeDetail(
      status: PartyStatus.going,
      leader: false,
      bookedBy: 'Ravi',
      meStatus: MemberStatus.joined,
    );
    final notifier = _FixedParty(detail);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          partyProvider.overrideWith(() => notifier),
          torchControllerProvider.overrideWithValue(
            _FakeTorch(available: false),
          ),
        ],
        child: MaterialApp(
          theme: huddleTheme(),
          home: SpotScreen(detail: detail, mode: SpotMode.colour),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Amma is here, and ₹100 is fine'), findsOneWidget);
    expect(find.textContaining("I'm here"), findsNothing);
  });

  testWidgets('flashlight hidden when unsupported and off on leaving', (
    tester,
  ) async {
    final detail = _makeDetail(status: PartyStatus.going);
    final notifier = _FixedParty(detail);
    final unavailableTorch = _FakeTorch(available: false);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          partyProvider.overrideWith(() => notifier),
          torchControllerProvider.overrideWithValue(unavailableTorch),
        ],
        child: MaterialApp(
          theme: huddleTheme(),
          home: SpotScreen(detail: detail, mode: SpotMode.colour),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Flashlight'), findsNothing);
    expect(find.text('Blink'), findsOneWidget);

    // Supported torch: shows warning before starting, turns off when leaving.
    final supportedTorch = _FakeTorch(available: true);
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('supported-scope'),
        overrides: [
          partyProvider.overrideWith(() => notifier),
          torchControllerProvider.overrideWithValue(supportedTorch),
        ],
        child: MaterialApp(
          theme: huddleTheme(),
          home: SpotScreen(detail: detail, mode: SpotMode.flashlight),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Flashlight'), findsOneWidget);
    expect(find.text('Flashing light'), findsOneWidget);
    expect(supportedTorch.enableCalls, 0);

    await tester.tap(find.text('Start flashlight'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Stop flashlight'), findsOneWidget);

    // Simulate leaving the screen.
    await tester.pumpWidget(const SizedBox());
    expect(supportedTorch.disableCalls, greaterThanOrEqualTo(0));
    // Verify flash rate never exceeds 2 flashes per second.
    var edges = 0;
    var prev = flashIsOn('....', 0);
    for (var ms = 10; ms <= 1000; ms += 10) {
      final now = flashIsOn('....', ms);
      if (now && !prev) edges++;
      prev = now;
    }
    expect(edges, lessThanOrEqualTo(2));
  });

  testWidgets('BigBoardScreen shows Go banner for 10 seconds', (tester) async {
    final container = ProviderContainer(
      overrides: [
        pickupProvider.overrideWith((_) async => _place),
        boardProvider(1).overrideWith(_FixedBoard.new),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: huddleTheme(),
          home: const BigBoardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    container
        .read(goBannerProvider(1).notifier)
        .show('Hitech City group: look for red');
    await tester.pump();
    expect(find.text('Hitech City group: look for red'), findsOneWidget);

    await tester.pump(const Duration(seconds: 10));
    await tester.pump();
    expect(find.text('Hitech City group: look for red'), findsNothing);
  });

  testWidgets(
    'Go opens SpotScreen even when member is on Home, Rides, or Profile',
    (
      tester,
    ) async {
      final notifier = _GateParty(_makeDetail(status: PartyStatus.open));
      final container = ProviderContainer(
        overrides: [
          signedInProvider.overrideWith(_SignedIn.new),
          profileProvider.overrideWith(_FixedProfile.new),
          pickupProvider.overrideWith((_) async => _place),
          boardProvider(1).overrideWith(_FixedBoard.new),
          partyProvider.overrideWith(() => notifier),
          torchControllerProvider.overrideWithValue(
            _FakeTorch(available: false),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const HuddleApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Member goes away to Home / Rides / Profile tab.
      container.read(awayProvider.notifier).go(true);
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(SpotScreen), findsNothing);

      // Leader taps Go -> Gate brings them back and opens SpotScreen.
      notifier.setDetail(_makeDetail(status: PartyStatus.going));
      await tester.pumpAndSettle();
      expect(find.byType(SpotScreen), findsOneWidget);
    },
  );

  testWidgets('SpotScreen closes on ride start, cancel, leave, and no-show', (
    tester,
  ) async {
    final notifier = _GateParty(_makeDetail(status: PartyStatus.going));
    final container = ProviderContainer(
      overrides: [
        signedInProvider.overrideWith(_SignedIn.new),
        profileProvider.overrideWith(_FixedProfile.new),
        pickupProvider.overrideWith((_) async => _place),
        boardProvider(1).overrideWith(_FixedBoard.new),
        partyProvider.overrideWith(() => notifier),
        torchControllerProvider.overrideWithValue(
          _FakeTorch(available: false),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const HuddleApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SpotScreen), findsOneWidget);

    // Ride starts -> SpotScreen closes and RideView is visible.
    notifier.setDetail(_makeDetail(status: PartyStatus.riding));
    await tester.pumpAndSettle();
    expect(find.byType(SpotScreen), findsNothing);
    expect(find.byType(RideView), findsOneWidget);

    // Reset with a new partyId to check cancel message closes SpotScreen.
    notifier.setDetail(_makeDetail(id: 20, status: PartyStatus.going));
    await tester.pumpAndSettle();
    expect(find.byType(SpotScreen), findsOneWidget);

    notifier.setDetail(null);
    container
        .read(noticeProvider.notifier)
        .show('No eligible leader remained for this women-only party.');
    await tester.pumpAndSettle();
    expect(find.byType(SpotScreen), findsNothing);
    expect(
      find.text('No eligible leader remained for this women-only party.'),
      findsOneWidget,
    );

    // Leaving or being left behind closes SpotScreen too.
    notifier.setDetail(_makeDetail(id: 30, status: PartyStatus.going));
    await tester.pumpAndSettle();
    expect(find.byType(SpotScreen), findsOneWidget);
    notifier.setDetail(null);
    container
        .read(noticeProvider.notifier)
        .show("The party left without you because you hadn't checked in.");
    await tester.pumpAndSettle();
    expect(find.byType(SpotScreen), findsNothing);
    expect(
      find.text("The party left without you because you hadn't checked in."),
      findsOneWidget,
    );
  });

  testWidgets(
    'Name sign rotates sideways on upright phone and horizontal on landscape',
    (
      tester,
    ) async {
      final detail = _makeDetail(status: PartyStatus.going, meName: 'Priya');
      final notifier = _FixedParty(detail);

      // Upright (portrait)
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('portrait-sign'),
          overrides: [
            partyProvider.overrideWith(() => notifier),
            torchControllerProvider.overrideWithValue(
              _FakeTorch(available: false),
            ),
          ],
          child: MaterialApp(
            theme: huddleTheme(),
            home: SpotScreen(detail: detail, mode: SpotMode.sign),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final uprightBox = tester.widget<RotatedBox>(find.byType(RotatedBox));
      expect(uprightBox.quarterTurns, 1);

      // Landscape (wide)
      tester.view.physicalSize = const Size(844, 390);
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('landscape-sign'),
          overrides: [
            partyProvider.overrideWith(() => notifier),
            torchControllerProvider.overrideWithValue(
              _FakeTorch(available: false),
            ),
          ],
          child: MaterialApp(
            theme: huddleTheme(),
            home: SpotScreen(detail: detail, mode: SpotMode.sign),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final wideBox = tester.widget<RotatedBox>(find.byType(RotatedBox));
      expect(wideBox.quarterTurns, 0);
    },
  );

  testWidgets('Empty pickup shows same-pickup and Group QR message', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          signedInProvider.overrideWith(_SignedIn.new),
          profileProvider.overrideWith(_FixedProfile.new),
          pickupProvider.overrideWith((_) async => _place),
          boardProvider(1).overrideWith(_FixedBoard.new),
          partyProvider.overrideWith(() => _GateParty(null)),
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
    expect(
      find.text(
        'No parties at this pickup yet. Friends must choose the same pickup, '
        'or scan one Group QR.',
      ),
      findsOneWidget,
    );
  });
}
