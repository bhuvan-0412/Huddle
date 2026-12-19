import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:huddle/core/format.dart';
import 'package:huddle/core/theme.dart';
import 'package:huddle/core/wav.dart';
import 'package:huddle/widgets/rings.dart';

void main() {
  test('money and distance read naturally', () {
    expect(rupees(50.0), '₹50');
    expect(rupees(33.34), '₹33.34');
    expect(metres(600), '600 m');
    expect(metres(1000), '1 km');
    expect(metres(1500), '1.5 km');
  });

  test('a recording becomes a valid 16 kHz mono WAV', () {
    final wav = wavFromPcm(Uint8List.fromList([1, 2, 3, 4]));
    expect(String.fromCharCodes(wav.buffer.asUint8List(0, 4)), 'RIFF');
    expect(wav.getUint32(24, Endian.little), 16000);
    expect(wav.getUint32(40, Endian.little), 4);
    expect(wav.buffer.asUint8List(44), [1, 2, 3, 4]);
  });

  test('every Go colour is easy to read', () {
    for (final go in goPalette) {
      final a = go.color.computeLuminance() + 0.05;
      final b = go.on.computeLuminance() + 0.05;
      expect(a > b ? a / b : b / a, greaterThan(4.5), reason: go.name);
    }
  });

  test('six parties at the same distance never cover each other', () {
    // The sizes on a 360 px wide phone, worst case: all on the outer ring.
    final spots = spread(List.filled(6, 137), 82);
    for (final (i, a) in spots.indexed) {
      expect(a.distance, closeTo(137, 0.001));
      for (final b in spots.skip(i + 1)) {
        expect((a - b).distance, greaterThan(78));
      }
    }
  });
}
