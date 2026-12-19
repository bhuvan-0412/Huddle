/// Converts between a normalised slider position (0..1) and a drop radius in
/// metres (100..5000).
///
/// The slider moves finely at short distances and coarsely at long ones:
/// - 100 m to 1000 m in 50 m steps (0.0 .. 0.45)
/// - 1000 m to 2000 m in 100 m steps (0.45 .. 0.70)
/// - 2000 m to 5000 m in 250 m steps (0.70 .. 1.0)
class RadiusScale {
  static const int minM = 100;
  static const int maxM = 5000;

  static const double _split1 = 0.45;
  static const double _split2 = 0.70;

  /// Exact slider position for any distance in [minM, maxM].
  /// Works for typed values between snapped steps without crashing.
  static double toSlider(int metres) {
    final m = metres.clamp(minM, maxM);
    if (m <= 1000) {
      return ((m - 100) / 900) * _split1;
    }
    if (m <= 2000) {
      return _split1 + ((m - 1000) / 1000) * (_split2 - _split1);
    }
    return _split2 + ((m - 2000) / 3000) * (1.0 - _split2);
  }

  /// Converts a slider position back to metres, snapping to:
  /// - 50 m below 1 km
  /// - 100 m from 1 km to 2 km
  /// - 250 m above 2 km
  static int fromSlider(double value) {
    final t = value.clamp(0.0, 1.0);
    if (t <= _split1) {
      final raw = 100 + (t / _split1) * 900;
      return ((raw / 50).round() * 50).clamp(minM, 1000);
    }
    if (t <= _split2) {
      final raw = 1000 + ((t - _split1) / (_split2 - _split1)) * 1000;
      return ((raw / 100).round() * 100).clamp(1000, 2000);
    }
    final raw = 2000 + ((t - _split2) / (1.0 - _split2)) * 3000;
    return ((raw / 250).round() * 250).clamp(2000, maxM);
  }

  /// Validates a typed metre value. Returns the integer value if valid,
  /// or null if outside [minM, maxM] or not a whole number.
  static int? parseTyped(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    final value = int.tryParse(trimmed);
    if (value == null || value < minM || value > maxM) return null;
    return value;
  }
}
