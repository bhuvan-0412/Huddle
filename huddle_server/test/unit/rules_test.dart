import 'package:huddle_server/src/business/matching.dart';
import 'package:huddle_server/src/business/phrasebook.dart';
import 'package:huddle_server/src/generated/protocol.dart';
import 'package:test/test.dart';

void main() {
  test(
    'distance between nearby Kondapur landmarks is a few hundred metres',
    () {
      final d = haversineM(17.4587, 78.3639, 17.4555, 78.3640);
      expect(d, closeTo(356, 5));
    },
  );

  test('a ₹150 fare for three is ₹50 each', () {
    expect(equalShare(150, 3), 50);
  });

  test('an uneven fare rounds up, so the leader is never short', () {
    expect(equalShare(100, 3), 33.34);
    expect(equalShare(100, 3) * 3, greaterThanOrEqualTo(100));
  });

  test('women-only parties are open to women only', () {
    for (final gender in [Gender.male, Gender.other, null]) {
      expect(isOpenTo(womenOnly: true, gender: gender), isFalse);
      expect(isOpenTo(womenOnly: false, gender: gender), isTrue);
    }
    expect(isOpenTo(womenOnly: true, gender: Gender.female), isTrue);
  });

  test('500 m is suggested after 9 pm in India', () {
    expect(suggestedRadiusM(DateTime.utc(2026, 12, 19, 14, 30)), 1000); // 8 pm
    expect(suggestedRadiusM(DateTime.utc(2026, 12, 19, 15, 30)), 500); // 9 pm
    expect(
      suggestedRadiusM(DateTime.utc(2026, 12, 19, 23, 29)),
      500,
    ); // 4:59 am
    expect(suggestedRadiusM(DateTime.utc(2026, 12, 19, 23, 30)), 1000); // 5 am
  });

  test('a hidden drop cannot be worked out from distances', () {
    Party at(double lat, double lng, {bool show = false}) => Party(
      leaderId: 1,
      placeId: 1,
      areaId: 1,
      dropLat: lat,
      dropLng: lng,
      vehicle: VehicleType.auto,
      seats: 3,
      joinMode: JoinMode.instant,
      womenOnly: false,
      showExactDrop: show,
      leavesAt: DateTime.utc(2026),
      status: PartyStatus.open,
      quotedFare: 150,
    );
    // Two homes on the same street look the same from everywhere.
    expect(publicDrop(at(17.45871, 78.36391)), (lat: 17.459, lng: 78.364));
    expect(publicDrop(at(17.45921, 78.36412)), (lat: 17.459, lng: 78.364));
    expect(publicDrop(at(17.45871, 78.36391, show: true)).lat, 17.45871);
  });

  test('quick replies translate from any language', () {
    final hindi = lookUpPhrase('ठीक है')!;
    expect(hindi[AppLanguage.en], 'OK');
    expect(lookUpPhrase('something else'), isNull);
  });

  test('a message language is read from its script', () {
    expect(languageOf('मैं आ रहा हूँ'), AppLanguage.hi);
    expect(languageOf('వస్తున్నాను'), AppLanguage.te);
    expect(languageOf('coming'), AppLanguage.en);
  });
}
