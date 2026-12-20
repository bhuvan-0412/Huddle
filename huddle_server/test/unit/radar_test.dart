import 'package:huddle_server/src/business/matching.dart';
import 'package:test/test.dart';

void main() {
  test('bearings run clockwise from north', () {
    expect(bearingDeg(17, 78, 17.01, 78), closeTo(0, 0.1));
    expect(bearingDeg(17, 78, 17, 78.01), closeTo(90, 0.1));
    expect(bearingDeg(17, 78, 16.99, 78), closeTo(180, 0.1));
    expect(bearingDeg(17, 78, 17, 77.99), closeTo(270, 0.1));
  });
}
