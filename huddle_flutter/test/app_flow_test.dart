import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huddle/client.dart' as app;
import 'package:huddle/core/theme.dart';
import 'package:huddle/features/find/pin_map_screen.dart';
import 'package:huddle/features/home/home_screen.dart';
import 'package:huddle/features/auth/profile_screen.dart';
import 'package:huddle/features/party/go_view.dart';
import 'package:huddle/features/party/look_back_screen.dart';
import 'package:huddle/features/party/spot_screen.dart';
import 'package:huddle/widgets/journey_bar.dart';
import 'package:huddle/features/profile/profile_hub_screen.dart';
import 'package:huddle/features/rides/rides_screen.dart';
import 'package:huddle/features/start/start_screen.dart';
import 'package:huddle/main.dart';
import 'package:huddle/providers/party.dart';
import 'package:huddle/providers/places.dart';
import 'package:huddle/providers/rider.dart';
import 'package:huddle/providers/session.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:latlong2/latlong.dart';

/// Stands in for the server, so these tests open the app the way a person
/// does: from [HuddleApp], with its real navigation.
class _FakeServer extends Client {
  _FakeServer() : super('http://localhost:1/');

  static final exitA = Place(
    id: 1,
    name: 'Exit A',
    lat: 17.4354,
    lng: 78.4447,
    group: false,
  );
  static final exitB = exitA.copyWith(id: 2, name: 'Exit B');
  static final charminar = Area(
    id: 1,
    name: 'Charminar',
    locality: 'Old City',
    lat: 17.3616,
    lng: 78.4747,
  );

  PartyDetail? current;
  bool refuseCreate = false;
  final calls = <String>[];
  Map<String, dynamic>? saved;
  Map<String, dynamic>? created;
  List<PartyView> board = [];
  List<PastRide> past = [];

  /// Whether the live update lands before the reply to the tap that caused it.
  void Function()? beforeReply;

  PartyDetail _detail(PartyStatus status) {
    final me = PublicMember(
      id: 1,
      shownName: 'Sana',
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
    return PartyDetail(
      party: PartyView(
        id: 7,
        place: exitA,
        dropLabel: 'Charminar',
        area: charminar,
        dropLat: charminar.lat,
        dropLng: charminar.lng,
        vehicle: VehicleType.auto,
        seats: 3,
        seatsTaken: 1,
        joinMode: JoinMode.instant,
        womenOnly: false,
        leavesAt: DateTime.now().add(const Duration(minutes: 10)),
        status: status,
        openAtMeet: status == PartyStatus.going,
        practice: false,
        leaderName: 'Sana',
        leaderEmailVerified: false,
        quotedFare: 180,
      ),
      me: me,
      members: [me],
      requests: const [],
      colorIndex: 0,
      share: 180,
    );
  }

  @override
  Future<T> callServerEndpoint<T>(
    String endpoint,
    String method,
    Map<String, dynamic> args, {
    bool authenticated = true,
  }) async {
    calls.add('$endpoint.$method');
    switch ('$endpoint.$method') {
      case 'profile.save':
        saved = args;
      case 'party.create':
        created = args;
        if (refuseCreate) throw HuddleException(message: 'Try again soon.');
        current = _detail(PartyStatus.open);
      case 'party.go':
        current = _detail(PartyStatus.going);
        beforeReply?.call();
        await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    final Object? reply = switch ('$endpoint.$method') {
      'party.create' || 'party.get' || 'party.current' => current,
      'party.place' => args['placeId'] == 2 ? exitB : exitA,
      'ride.past' => past,
      'party.areas' => [charminar],
      'party.suggestedRadius' => 1000,
      'party.board' || 'party.search' => board,
      'chat.list' => <ChatLine>[],
      'chat.quickReplies' => <String>[],
      'safety.blocked' => <BlockedPerson>[],
      'party.go' => null,
      'profile.save' => signUp.copyWith(complete: true),
      'profile.preview' => _detail(PartyStatus.open).me,
      _ => throw UnimplementedError('$endpoint.$method'),
    };
    return reply as T;
  }

  @override
  dynamic callStreamingServerEndpoint<T, G>(
    String endpoint,
    String method,
    Map<String, dynamic> args,
    Map<String, Stream> streams, {
    bool authenticated = true,
  }) => Stream<G>.empty();
}

final signUp = MyProfile(
  phone: '+919000000072',
  displayName: '',
  username: 'Green Parrot 567',
  showUsername: true,
  language: AppLanguage.en,
  emergencyContact: '',
  womenOnlyPaused: false,
  complete: false,
);

class _SignedIn extends SignedIn {
  @override
  bool build() => true;
}

class _Profile extends ProfileNotifier {
  @override
  Future<MyProfile> build() async => MyProfile(
    phone: '+919000000071',
    displayName: 'Sana',
    username: 'Blue Mango 42',
    showUsername: true,
    gender: Gender.male,
    language: AppLanguage.en,
    emergencyContact: '+919111111111',
    womenOnlyPaused: false,
    complete: true,
  );
}

class _Woman extends _Profile {
  @override
  Future<MyProfile> build() async =>
      (await super.build()).copyWith(gender: Gender.female);
}

class _At extends PickupId {
  @override
  int? build() => 1;
}

class _To extends Destination {
  @override
  Spot? build() => (
    landmark: _FakeServer.charminar,
    lat: _FakeServer.charminar.lat,
    lng: _FakeServer.charminar.lng,
    name: 'Charminar',
    origin: null,
  );
}

void main() {
  final server = _FakeServer();
  final overrides = [
    signedInProvider.overrideWith(_SignedIn.new),
    profileProvider.overrideWith(_Profile.new),
    destinationProvider.overrideWith(_To.new),
    pickupIdProvider.overrideWith(_At.new),
  ];

  setUpAll(() => app.client = server);
  setUp(() {
    server
      ..current = null
      ..refuseCreate = false
      ..board = []
      ..past = []
      ..beforeReply = null;
  });

  /// Steps past animations. Live screens never settle, so this doesn't wait.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openApp(
    WidgetTester tester, {
    bool woman = false,
    bool pickup = true,
    double height = 844,
  }) async {
    tester.view
      ..physicalSize = Size(390, height)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          overrides[0],
          profileProvider.overrideWith(woman ? _Woman.new : _Profile.new),
          overrides[2],
          if (pickup) overrides[3],
        ],
        retry: (_, _) => null,
        child: const HuddleApp(),
      ),
    );
    await settle(tester);
  }

  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  }

  Future<void> fillFare(WidgetTester tester) async {
    await tester.tap(find.text('Create a party'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.widgetWithText(TextField, 'Fare'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.widgetWithText(TextField, 'Fare'), '180');
    await settle(tester);
  }

  testWidgets('creating a party opens Gather, then Go anyway opens Meet', (
    tester,
  ) async {
    await openApp(tester);
    await fillFare(tester);
    await tester.tap(find.text('Create party'));
    await settle(tester);
    expect(find.text('Wait 3 min'), findsOneWidget);
    expect(find.text('Go anyway'), findsOneWidget);

    await tester.tap(find.text('Go anyway'));
    await settle(tester);
    // The live update arrives first and closes the dialog.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AlertDialog)),
    );
    server.beforeReply = () =>
        container.read(partyProvider.notifier).open(server.current!);
    await tester.tap(find.text('Go anyway').last);
    await settle(tester);
    expect(find.byType(SpotScreen), findsOneWidget);
    await tester.tap(find.text('Back to Meet'));
    await settle(tester);
    expect(find.byType(GoView), findsOneWidget);
    expect(find.text('Start ride alone'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a failed create and a new pickup keep what was typed', (
    tester,
  ) async {
    server.refuseCreate = true;
    await openApp(tester);
    await fillFare(tester);
    await tester.tap(find.text('Create party'));
    await settle(tester);
    final fare = find.widgetWithText(TextField, 'Fare');
    expect(tester.widget<TextField>(fare).controller!.text, '180');

    ProviderScope.containerOf(
      tester.element(fare),
    ).read(pickupIdProvider.notifier).choose(2);
    await settle(tester);
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, 2000),
    );
    await settle(tester);
    expect(find.text('Exit B'), findsOneWidget);
    expect(find.textContaining('₹180'), findsWidgets);
    await closeApp(tester);
  });

  testWidgets('going back from a party shows home and keeps the party', (
    tester,
  ) async {
    await openApp(tester);
    await fillFare(tester);
    await tester.tap(find.text('Create party'));
    await settle(tester);
    server.calls.clear();

    await tester.tap(find.byTooltip('Home. Your party stays open.'));
    await settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Create a party'), findsNothing);
    await tester.tap(find.textContaining('Return to your party'));
    await settle(tester);
    expect(find.text('Go anyway'), findsOneWidget);

    // The phone's own back button does the same.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(server.calls, isNot(contains('party.leave')));

    // A new stage brings them back by itself.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    );
    container
        .read(partyProvider.notifier)
        .open(server._detail(PartyStatus.going));
    await settle(tester);
    expect(find.byType(SpotScreen), findsOneWidget);
    await tester.tap(find.text('Back to Meet'));
    await settle(tester);
    expect(find.byType(GoView), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('Meet looks back at Gather and can fill the phone', (
    tester,
  ) async {
    server.current = server._detail(PartyStatus.going);
    await openApp(tester);
    expect(find.byType(SpotScreen), findsOneWidget);
    await tester.tap(find.text('Back to Meet'));
    await settle(tester);
    await tester.tap(find.text('Gather'));
    await settle(tester);
    expect(find.byType(LookBackScreen), findsOneWidget);
    expect(find.text('Change fare'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    await tester.dragFrom(const Offset(10, 400), const Offset(0, -500));
    await settle(tester);
    await tester.tap(find.text('Name sign'));
    await settle(tester);
    expect(find.byType(SpotScreen), findsOneWidget);
    for (final mode in SpotMode.values) {
      if (mode == SpotMode.flashlight) {
        expect(find.text(mode.label), findsNothing);
        continue;
      }
      await tester.tap(find.text(mode.label).last);
      await settle(tester);
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.text('Back to Meet'));
    await settle(tester);
    expect(find.byType(GoView), findsOneWidget);
    await closeApp(tester);
  });

  PartyView womenOnly() => server
      ._detail(PartyStatus.open)
      .party
      .copyWith(id: 9, womenOnly: true, dropLabel: 'Her stop');

  testWidgets('women-only parties have their own box, for women riders only', (
    tester,
  ) async {
    server.board = [womenOnly()];
    await openApp(tester, woman: true, height: 2000);
    expect(find.text('Women only'), findsOneWidget);
    // Only in that box, not again among the others.
    expect(find.text('Her stop'), findsOneWidget);
    expect(find.text('No match yet'), findsOneWidget);
    expect(find.text('Join'), findsOneWidget);

    await tester.tap(find.text('Create women-only party'));
    await settle(tester);
    expect(find.text('Women-only party'), findsOneWidget);
    expect(find.text('Only women can ride.'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets(
    'a man never sees women-only parties, even when booking for a woman',
    (
      tester,
    ) async {
      await openApp(tester, height: 2000);
      expect(find.text('Women only'), findsNothing);

      await tester.tap(find.text('Me'));
      await settle(tester);
      await tester.tap(find.text('Someone else'));
      await settle(tester);
      await tester.tap(find.text('Done'));
      await settle(tester);
      expect(find.text('Add their name and gender.'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Their name'),
        'Amma',
      );
      await tester.tap(find.text('Female'));
      server.board = [womenOnly()];
      await tester.tap(find.text('Done'));
      await settle(tester);
      expect(find.text('Amma'), findsOneWidget);
      expect(find.text('Women only'), findsNothing);

      await fillFare(tester);
      await tester.tap(find.text('Create party'));
      await settle(tester);
      expect((server.created!['rider'] as Rider).name, 'Amma');
      final container = ProviderScope.containerOf(
        tester.element(find.text('Go anyway')),
      );
      expect(container.read(riderProvider), isNull);
      await closeApp(tester);
    },
  );

  testWidgets('without a pickup, home asks for one and shows no board', (
    tester,
  ) async {
    server.calls.clear();
    await openApp(tester, pickup: false);
    expect(find.text('Use my location'), findsWidgets);
    expect(find.text('Set your pickup'), findsOneWidget);
    expect(server.calls, isNot(contains('party.board')));
    await fillFare(tester);
    await tester.tap(find.text('Create party'));
    await settle(tester);
    expect(find.text('Choose a pickup.'), findsOneWidget);
    expect(server.calls, isNot(contains('party.create')));
    await closeApp(tester);
  });

  testWidgets('tabs reach past rides, profile and a practice ride', (
    tester,
  ) async {
    server.past = [
      PastRide(
        partyId: 3,
        from: 'Near Ameerpet',
        to: 'Charminar',
        endedAt: DateTime.now(),
        people: 3,
        share: 60,
        riderName: 'Amma',
      ),
    ];
    await openApp(tester, height: 1600);
    await tester.tap(find.text('Rides'));
    await settle(tester);
    expect(find.text('₹60'), findsOneWidget);
    expect(find.text('For Amma'), findsOneWidget);

    await tester.tap(find.text('Profile').last);
    await settle(tester);
    await tester.tap(find.text('Try a practice ride'));
    await settle(tester);
    expect(find.text('Practice ride'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Fare'), '180');
    await tester.tap(find.text('Start practice'));
    await settle(tester);
    expect(server.created!['practice'], isTrue);
    expect(find.text('Go anyway'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('sign-up starts on the real name and can use the nickname', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: huddleTheme(),
          home: ProfileScreen(profile: signUp),
        ),
      ),
    );
    await tester.tap(find.text('Start using Huddle'));
    await settle(tester);
    expect(
      find.text('Enter your name, or choose the nickname.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField).first, 'Sana');
    await tester.enterText(find.byType(TextField).last, '9111111111');
    await tester.tap(find.text('Female'));
    await tester.tap(find.text('Start using Huddle'));
    await settle(tester);
    expect(server.saved!['showUsername'], isFalse);
    expect(server.saved!['displayName'], 'Sana');

    await tester.tap(find.text('Nickname: Green Parrot 567'));
    await settle(tester);
    await tester.tap(find.text('Start using Huddle'));
    await settle(tester);
    expect(server.saved!['showUsername'], isTrue);
  });

  group('a moved pin', () {
    Future<String> labelAt(
      WidgetTester tester,
      double north, {
      Spot? start,
      void Function(Spot?)? onUsed,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: overrides,
          child: MaterialApp(
            theme: huddleTheme(),
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () async => onUsed?.call(
                  await Navigator.of(context).push<Spot>(
                    MaterialPageRoute(
                      builder: (_) => PinMapScreen(
                        note: 'Note',
                        start: start,
                        landmarksOverride: const [],
                      ),
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await settle(tester);
      final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
      map.mapController!.move(
        const Distance().offset(const LatLng(17.33, 78.46), north, 0),
        16,
      );
      await settle(tester);
      final labels = [
        'Falaknuma Palace',
        'Near Falaknuma Palace',
        'Near Near Falaknuma Palace',
        'Your pin on the map',
      ].where((l) => find.text(l).evaluate().isNotEmpty).toList();
      await tester.tap(find.text('Use this spot'));
      await settle(tester);
      return labels.single;
    }

    testWidgets('is named honestly, also after it is saved and moved again', (
      tester,
    ) async {
      const Spot palace = (
        landmark: null,
        lat: 17.33,
        lng: 78.46,
        name: 'Falaknuma Palace',
        origin: null,
      );
      Spot? used;
      void keep(Spot? s) => used = s;

      expect(
        await labelAt(tester, 50, start: palace, onUsed: keep),
        'Falaknuma Palace',
      );
      expect(
        await labelAt(tester, 300, start: used, onUsed: keep),
        'Near Falaknuma Palace',
      );
      expect(
        await labelAt(tester, 600, start: used, onUsed: keep),
        'Near Falaknuma Palace',
      );
      expect(
        await labelAt(tester, 1500, start: used, onUsed: keep),
        'Your pin on the map',
      );
      expect(used!.name, isNull);
    });
  });

  group('nothing overflows at 320 px and 200% text:', () {
    for (final (name, screen) in [
      ('home', const HomeScreen()),
      ('map search', const PinMapScreen(note: 'Nobody sees it.')),
      ('profile', const ProfileHubScreen()),
      ('rides', const RidesScreen()),
      ('create', const StartScreen()),
      ('sign-up', ProfileScreen(profile: signUp)),
      (
        'look back',
        LookBackScreen(
          detail: server._detail(PartyStatus.riding),
          step: JourneyStep.gather,
        ),
      ),
      ('Meet', GoView(detail: server._detail(PartyStatus.going))),
      for (final m in SpotMode.values)
        (
          'spotting with ${m.label}',
          SpotScreen(detail: server._detail(PartyStatus.going), mode: m),
        ),
    ]) {
      testWidgets(name, (tester) async {
        tester.view
          ..physicalSize = const Size(320, 640)
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(
          ProviderScope(
            overrides: overrides,
            child: MaterialApp(theme: huddleTheme(), home: screen),
          ),
        );
        await settle(tester);
        final list = find.byType(Scrollable);
        for (var i = 0; i < 6 && list.evaluate().isNotEmpty; i++) {
          await tester.drag(
            list.first,
            const Offset(0, -400),
            warnIfMissed: false,
          );
          await tester.pump();
        }
        expect(tester.takeException(), isNull);
        await closeApp(tester);
      });
    }
  });
}
