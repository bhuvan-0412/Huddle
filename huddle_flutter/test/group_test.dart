import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huddle/core/theme.dart';
import 'package:huddle/features/group/group_screen.dart';
import 'package:huddle/features/group/join_group_screen.dart';
import 'package:huddle/features/home/home_screen.dart';
import 'package:huddle/providers/board.dart';
import 'package:huddle/providers/groups.dart';
import 'package:huddle/providers/party.dart';
import 'package:huddle/providers/places.dart';
import 'package:huddle/providers/session.dart';
import 'package:huddle_client/huddle_client.dart';

class _SignedIn extends SignedIn {
  @override
  bool build() => true;
}

class _Me extends ProfileNotifier {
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

class _Board extends BoardNotifier {
  _Board() : super(5);

  @override
  Future<Board> build() async => (parties: const <PartyView>[], watching: 2);
}

class _NoParty extends PartyNotifier {
  @override
  Future<PartyDetail?> build() async => null;
}

class _Link extends StartCode {
  @override
  String? build() => 'ABCDEFGH';
}

/// Lets a test change what the server says about who is going where.
class _Seats extends Notifier<int> {
  @override
  int build() => 0;

  void open(int seats) => state = seats;
}

final _seats = NotifierProvider<_Seats, int>(_Seats.new);
final _kukatpally = Area(
  id: 3,
  name: 'Kukatpally',
  locality: 'Kukatpally',
  lat: 17.4948,
  lng: 78.3996,
);

Place _group({bool ended = false}) => Place(
  id: 5,
  name: 'Classroom 204',
  lat: 17.44,
  lng: 78.38,
  group: true,
  code: 'ABCDEFGH',
  closesAt: DateTime.now().toUtc().add(Duration(minutes: ended ? -5 : 90)),
);

Widget _app(Widget home, {Place? group}) => ProviderScope(
  retry: (_, _) => null,
  overrides: [
    signedInProvider.overrideWith(_SignedIn.new),
    profileProvider.overrideWith(_Me.new),
    partyProvider.overrideWith(_NoParty.new),
    suggestedRadiusProvider.overrideWith((_) async => 1000),
    areasProvider.overrideWith((_) async => [_kukatpally]),
    myGroupsProvider.overrideWith((_) async => [_group()]),
    boardProvider(5).overrideWith(_Board.new),
    joinLinkProvider(
      5,
    ).overrideWith((_) async => 'https://example.com/?group=ABCDEFGH'),
    if (group != null) ...[
      pickupProvider.overrideWith((_) async => group),
      groupPlaceProvider(5).overrideWith((_) async => group),
    ],
    goingProvider(5).overrideWith(
      (ref) async => [
        AreaGoing(
          area: _kukatpally,
          waiting: 5,
          openSeats: ref.watch(_seats),
          mine: true,
        ),
      ],
    ),
  ],
  child: MaterialApp(theme: huddleTheme(), home: home),
);

void main() {
  test('a code is read from any way of typing it', () {
    for (final typed in [
      'ABCDEFGH',
      ' abcd-efgh ',
      'abcd efgh',
      'https://x.app/?group=ABCDEFGH',
      'Join Class on Huddle: https://x.app/?group=abcdefgh#top',
    ]) {
      expect(groupCodeFrom(typed), 'ABCDEFGH', reason: typed);
    }
    expect(readableCode('ABCDEFGH'), 'ABCD-EFGH');
  });

  test('a group opened by link stays left', () async {
    final box = ProviderContainer(
      overrides: [startCodeProvider.overrideWith(_Link.new)],
    );
    addTearDown(box.dispose);
    expect(box.read(startCodeProvider), 'ABCDEFGH');
    box.read(pickupIdProvider.notifier).reset();
    expect(box.read(startCodeProvider), isNull);
    expect(await box.read(pickupProvider.future), isNull);
  });

  testWidgets('a short code is explained and keeps what was typed', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const JoinGroupScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Your groups'), findsOneWidget);
    expect(find.text('Classroom 204'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();
    expect(find.text('A group code has 8 letters and numbers.'), findsOne);
    expect(find.text('abc'), findsOneWidget);
  });

  testWidgets('a wrong link offers another code or no group', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          startCodeProvider.overrideWith(_Link.new),
          signedInProvider.overrideWith(_SignedIn.new),
          profileProvider.overrideWith(_Me.new),
          partyProvider.overrideWith(_NoParty.new),
          suggestedRadiusProvider.overrideWith((_) async => 1000),
          areasProvider.overrideWith((_) async => const <Area>[]),
          myGroupsProvider.overrideWith((_) async => const <Place>[]),
        ],
        child: MaterialApp(theme: huddleTheme(), home: const HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Try another code'), findsOneWidget);
    await tester.ensureVisible(find.text('Continue without a group'));
    await tester.tap(find.text('Continue without a group'));
    await tester.pumpAndSettle();
    expect(find.text('Set your pickup'), findsOneWidget);
  });

  testWidgets('the group screen shows the code, time and counts', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(GroupScreen(group: _group()), group: _group()),
    );
    await tester.pumpAndSettle();
    expect(find.text('ABCD-EFGH'), findsOneWidget);
    expect(find.byTooltip('Copy the code'), findsOneWidget);
    expect(find.textContaining('open until'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Kukatpally (you)'), 200);
    expect(find.text('5 waiting, no party yet'), findsOneWidget);
  });

  testWidgets('an ended group stops both screens', (tester) async {
    final ended = _group(ended: true);
    await tester.pumpWidget(_app(GroupScreen(group: _group()), group: ended));
    await tester.pumpAndSettle();
    expect(find.text('This group has ended'), findsOneWidget);
    expect(find.text('Send link'), findsNothing);

    await tester.pumpWidget(Container());
    await tester.pumpWidget(_app(const HomeScreen(), group: ended));
    await tester.pumpAndSettle();
    expect(find.text('This group has ended'), findsOneWidget);
    expect(find.text('Leave this group'), findsOneWidget);
    expect(find.text('Create a party'), findsNothing);
    expect(find.text('Choose a destination'), findsNothing);
  });

  testWidgets('no party yet starts one to that area', (tester) async {
    await tester.pumpWidget(_app(const HomeScreen(), group: _group()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Start this party'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start this party'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsNothing);
    expect(find.text('Kukatpally'), findsWidgets);
  });

  testWidgets('someone waiting hears that seats just opened', (tester) async {
    await tester.pumpWidget(_app(const HomeScreen(), group: _group()));
    await tester.pumpAndSettle();
    final box = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    );
    box.read(_seats.notifier).open(3);
    await tester.pumpAndSettle();
    expect(find.text('A party to Kukatpally just opened'), findsOneWidget);
    expect(find.text('5 waiting, 3 seats open'), findsOneWidget);
    expect(find.text('See parties'), findsWidgets);
  });

  testWidgets('nothing overflows at 320 px and 200% text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (final screen in [
      const JoinGroupScreen(),
      const NewGroupScreen(),
      GroupScreen(group: _group()),
      const HomeScreen(),
    ]) {
      await tester.pumpWidget(Container());
      await tester.pumpWidget(_app(screen, group: _group()));
      await tester.pumpAndSettle();
      final lists = find.byType(Scrollable);
      if (lists.evaluate().isNotEmpty) {
        await tester.drag(lists.first, const Offset(0, -600));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull, reason: '$screen');
    }
  });
}
