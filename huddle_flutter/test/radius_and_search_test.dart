import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huddle/core/format.dart';
import 'package:huddle/features/find/pin_map_screen.dart';
import 'package:huddle/features/home/radius.dart';
import 'package:huddle_client/huddle_client.dart';

void main() {
  group('RadiusScale', () {
    test('converts slider positions and metres both ways', () {
      for (final m in [
        100,
        250,
        500,
        750,
        1000,
        1200,
        1500,
        2000,
        3500,
        5000,
      ]) {
        final t = RadiusScale.toSlider(m);
        expect(t, inInclusiveRange(0.0, 1.0));
        expect(RadiusScale.fromSlider(t), m);
      }
    });

    test('handles typed values between snapped steps', () {
      final t = RadiusScale.toSlider(1350);
      expect(t, greaterThan(RadiusScale.toSlider(1300)));
      expect(t, lessThan(RadiusScale.toSlider(1400)));
      expect(RadiusScale.parseTyped('1350'), 1350);
      expect(RadiusScale.parseTyped('99'), isNull);
      expect(RadiusScale.parseTyped('5001'), isNull);
      expect(RadiusScale.parseTyped('abc'), isNull);
    });

    test('formats metres and km correctly', () {
      expect(metres(500), '500 m');
      expect(metres(1000), '1 km');
      expect(metres(1350), '1.35 km');
      expect(metres(1500), '1.5 km');
    });
  });

  testWidgets('choosing a search result names the spot on PinMapScreen', (
    tester,
  ) async {
    final landmarks = [
      Area(
        name: 'Charminar',
        locality: 'Old City',
        lat: 17.3616,
        lng: 78.4747,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: PinMapScreen(
            note: 'Test note',
            landmarksOverride: landmarks,
            searchPlaces: (_) async => const [],
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Charminar');
    await tester.pump();

    expect(find.text('Charminar'), findsWidgets);
    await tester.tap(find.byType(ListTile).first);
    await tester.pump();

    expect(find.text('Charminar'), findsWidgets);
    expect(find.text('Use this spot'), findsOneWidget);
  });
}
