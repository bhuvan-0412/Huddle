import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../core/theme.dart';

/// Four people facing each other, in the app's green and lilac.
class HuddleMark extends StatelessWidget {
  const HuddleMark({super.key, this.size = 120, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: _Mark(onDark)),
  );
}

/// The mark beside the name. The letters are drawn as shapes, so they look the
/// same everywhere and need no extra font.
class HuddleLogo extends StatelessWidget {
  const HuddleLogo({super.key, this.height = 32, this.onDark = false});

  /// The height of the mark.
  final double height;
  final bool onDark;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Huddle',
    header: true,
    excludeSemantics: true,
    // Shrinks rather than spilling over beside other buttons.
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HuddleMark(size: height, onDark: onDark),
          SizedBox(width: height * 0.2),
          CustomPaint(
            size: Size(height * 0.62 * _wordWidth / 100, height * 0.62),
            painter: _Word(onDark ? const Color(0xFFFFFFFF) : HuddleColors.ink),
          ),
        ],
      ),
    ),
  );
}

class _Mark extends CustomPainter {
  const _Mark(this.onDark);

  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = onDark
        ? const [Color(0xFFFFFFFF), HuddleColors.lilac]
        : const [HuddleColors.ink, Color(0xFF9878E6)];
    canvas.scale(size.width / 240);
    for (var i = 0; i < 4; i++) {
      final paint = Paint()..color = colors[i % 2];
      canvas
        ..drawCircle(const Offset(25, 25), 23, paint)
        ..drawPath(_body, paint)
        // Turn about the middle for the next person.
        ..translate(120, 120)
        ..rotate(math.pi / 2)
        ..translate(-120, -120);
    }
  }

  @override
  bool shouldRepaint(_Mark old) => old.onDark != onDark;
}

class _Word extends CustomPainter {
  const _Word(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.height / 100);
    canvas.drawPath(_word, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Word old) => old.color != color;
}

/// One person, in a square of 240 that holds all four.
final _body = Path()
  ..moveTo(3, 122)
  ..cubicTo(2, 88, 14, 62, 42, 55)
  ..cubicTo(62, 50, 74, 34, 96, 33)
  ..cubicTo(110, 33, 112, 48, 100, 56)
  ..cubicTo(88, 64, 82, 70, 88, 82)
  ..cubicTo(96, 96, 94, 110, 82, 112)
  ..cubicTo(68, 114, 62, 98, 46, 98)
  ..cubicTo(28, 98, 20, 122, 3, 122)
  ..close();

const _wordWidth = 424.5;

/// "huddle" set in Quicksand Bold, 100 high.
final _word = Path()
  ..moveTo(37.5, 26)
  ..quadraticBezierTo(47.1, 26, 52.1, 30.1)
  ..quadraticBezierTo(57.1, 34.3, 58.9, 41.1)
  ..quadraticBezierTo(60.8, 48, 60.8, 56.4)
  ..lineTo(60.8, 90.5)
  ..quadraticBezierTo(60.8, 94, 58.5, 96.3)
  ..quadraticBezierTo(56.3, 98.7, 52.8, 98.7)
  ..quadraticBezierTo(49.3, 98.7, 47.1, 96.3)
  ..quadraticBezierTo(44.8, 94, 44.8, 90.5)
  ..lineTo(44.8, 56.4)
  ..quadraticBezierTo(44.8, 52, 43.7, 48.5)
  ..quadraticBezierTo(42.7, 44.9, 39.9, 42.8)
  ..quadraticBezierTo(37.1, 40.7, 31.9, 40.7)
  ..quadraticBezierTo(26.8, 40.7, 23.2, 42.8)
  ..quadraticBezierTo(19.6, 44.9, 17.8, 48.5)
  ..quadraticBezierTo(16, 52, 16, 56.4)
  ..lineTo(16, 90.5)
  ..quadraticBezierTo(16, 94, 13.7, 96.3)
  ..quadraticBezierTo(11.5, 98.7, 8, 98.7)
  ..quadraticBezierTo(4.5, 98.7, 2.3, 96.3)
  ..quadraticBezierTo(0, 94, 0, 90.5)
  ..lineTo(0, 8.1)
  ..quadraticBezierTo(0, 4.7, 2.3, 2.3)
  ..quadraticBezierTo(4.5, 0, 8, 0)
  ..quadraticBezierTo(11.5, 0, 13.7, 2.3)
  ..quadraticBezierTo(16, 4.7, 16, 8.1)
  ..lineTo(16, 37.6)
  ..quadraticBezierTo(16.7, 36.8, 17.3, 35.9)
  ..quadraticBezierTo(19.5, 33.3, 22.5, 31.1)
  ..quadraticBezierTo(25.6, 28.8, 29.3, 27.4)
  ..quadraticBezierTo(33.1, 26, 37.5, 26)
  ..close()
  ..moveTo(131.1, 27.3)
  ..quadraticBezierTo(134.5, 27.3, 136.8, 29.7)
  ..quadraticBezierTo(139.1, 32, 139.1, 35.5)
  ..lineTo(139.1, 69.3)
  ..quadraticBezierTo(139.1, 83.5, 131.2, 91.7)
  ..quadraticBezierTo(123.3, 100, 108.5, 100)
  ..quadraticBezierTo(93.7, 100, 85.9, 91.7)
  ..quadraticBezierTo(78.1, 83.5, 78.1, 69.3)
  ..lineTo(78.1, 35.5)
  ..quadraticBezierTo(78.1, 32, 80.4, 29.7)
  ..quadraticBezierTo(82.7, 27.3, 86.1, 27.3)
  ..quadraticBezierTo(89.6, 27.3, 91.9, 29.7)
  ..quadraticBezierTo(94.1, 32, 94.1, 35.5)
  ..lineTo(94.1, 69.3)
  ..quadraticBezierTo(94.1, 77.5, 97.7, 81.4)
  ..quadraticBezierTo(101.3, 85.3, 108.5, 85.3)
  ..quadraticBezierTo(115.9, 85.3, 119.5, 81.4)
  ..quadraticBezierTo(123.1, 77.5, 123.1, 69.3)
  ..lineTo(123.1, 35.5)
  ..quadraticBezierTo(123.1, 32, 125.3, 29.7)
  ..quadraticBezierTo(127.6, 27.3, 131.1, 27.3)
  ..close()
  ..moveTo(214.8, 0)
  ..quadraticBezierTo(218.3, 0, 220.5, 2.3)
  ..quadraticBezierTo(222.8, 4.5, 222.8, 8.1)
  ..lineTo(222.8, 90.5)
  ..quadraticBezierTo(222.8, 94, 220.5, 96.3)
  ..quadraticBezierTo(218.3, 98.7, 214.8, 98.7)
  ..quadraticBezierTo(211.3, 98.7, 209.1, 96.3)
  ..quadraticBezierTo(206.8, 94, 206.8, 90.7)
  ..quadraticBezierTo(205.2, 92.5, 202.8, 94.3)
  ..quadraticBezierTo(199.6, 96.7, 195.3, 98.3)
  ..quadraticBezierTo(190.9, 100, 185.9, 100)
  ..quadraticBezierTo(176.7, 100, 169.2, 95.3)
  ..quadraticBezierTo(161.7, 90.5, 157.4, 82.2)
  ..quadraticBezierTo(153.1, 73.9, 153.1, 63.1)
  ..quadraticBezierTo(153.1, 52.1, 157.4, 43.8)
  ..quadraticBezierTo(161.7, 35.5, 169.1, 30.7)
  ..quadraticBezierTo(176.4, 26, 185.3, 26)
  ..quadraticBezierTo(191.1, 26, 195.9, 27.7)
  ..quadraticBezierTo(200.7, 29.5, 204.3, 32.1)
  ..quadraticBezierTo(205.6, 33.2, 206.8, 34.3)
  ..lineTo(206.8, 8.1)
  ..quadraticBezierTo(206.8, 4.7, 209.1, 2.3)
  ..quadraticBezierTo(211.3, 0, 214.8, 0)
  ..close()
  ..moveTo(187.9, 85.3)
  ..quadraticBezierTo(193.7, 85.3, 198.1, 82.4)
  ..quadraticBezierTo(202.5, 79.5, 205, 74.4)
  ..quadraticBezierTo(207.5, 69.3, 207.5, 63.1)
  ..quadraticBezierTo(207.5, 56.7, 205, 51.6)
  ..quadraticBezierTo(202.5, 46.5, 198.1, 43.6)
  ..quadraticBezierTo(193.7, 40.7, 187.9, 40.7)
  ..quadraticBezierTo(182.1, 40.7, 177.7, 43.6)
  ..quadraticBezierTo(173.3, 46.5, 170.9, 51.6)
  ..quadraticBezierTo(168.4, 56.7, 168.4, 63.1)
  ..quadraticBezierTo(168.4, 69.3, 170.9, 74.4)
  ..quadraticBezierTo(173.3, 79.5, 177.7, 82.4)
  ..quadraticBezierTo(182.1, 85.3, 187.9, 85.3)
  ..close()
  ..moveTo(298.5, 0)
  ..quadraticBezierTo(302, 0, 304.3, 2.3)
  ..quadraticBezierTo(306.5, 4.5, 306.5, 8.1)
  ..lineTo(306.5, 90.5)
  ..quadraticBezierTo(306.5, 94, 304.3, 96.3)
  ..quadraticBezierTo(302, 98.7, 298.5, 98.7)
  ..quadraticBezierTo(295.1, 98.7, 292.8, 96.3)
  ..quadraticBezierTo(290.5, 94, 290.5, 90.7)
  ..quadraticBezierTo(288.9, 92.5, 286.5, 94.3)
  ..quadraticBezierTo(283.3, 96.7, 279, 98.3)
  ..quadraticBezierTo(274.7, 100, 269.6, 100)
  ..quadraticBezierTo(260.4, 100, 252.9, 95.3)
  ..quadraticBezierTo(245.5, 90.5, 241.1, 82.2)
  ..quadraticBezierTo(236.8, 73.9, 236.8, 63.1)
  ..quadraticBezierTo(236.8, 52.1, 241.1, 43.8)
  ..quadraticBezierTo(245.5, 35.5, 252.8, 30.7)
  ..quadraticBezierTo(260.1, 26, 269.1, 26)
  ..quadraticBezierTo(274.8, 26, 279.6, 27.7)
  ..quadraticBezierTo(284.4, 29.5, 288, 32.1)
  ..quadraticBezierTo(289.3, 33.2, 290.5, 34.3)
  ..lineTo(290.5, 8.1)
  ..quadraticBezierTo(290.5, 4.7, 292.8, 2.3)
  ..quadraticBezierTo(295.1, 0, 298.5, 0)
  ..close()
  ..moveTo(271.6, 85.3)
  ..quadraticBezierTo(277.5, 85.3, 281.9, 82.4)
  ..quadraticBezierTo(286.3, 79.5, 288.7, 74.4)
  ..quadraticBezierTo(291.2, 69.3, 291.2, 63.1)
  ..quadraticBezierTo(291.2, 56.7, 288.7, 51.6)
  ..quadraticBezierTo(286.3, 46.5, 281.9, 43.6)
  ..quadraticBezierTo(277.5, 40.7, 271.6, 40.7)
  ..quadraticBezierTo(265.9, 40.7, 261.5, 43.6)
  ..quadraticBezierTo(257.1, 46.5, 254.6, 51.6)
  ..quadraticBezierTo(252.1, 56.7, 252.1, 63.1)
  ..quadraticBezierTo(252.1, 69.3, 254.6, 74.4)
  ..quadraticBezierTo(257.1, 79.5, 261.5, 82.4)
  ..quadraticBezierTo(265.9, 85.3, 271.6, 85.3)
  ..close()
  ..moveTo(341.2, 90.5)
  ..quadraticBezierTo(341.2, 94, 338.9, 96.3)
  ..quadraticBezierTo(336.5, 98.7, 333.1, 98.7)
  ..quadraticBezierTo(329.7, 98.7, 327.5, 96.3)
  ..quadraticBezierTo(325.2, 94, 325.2, 90.5)
  ..lineTo(325.2, 8.1)
  ..quadraticBezierTo(325.2, 4.7, 327.5, 2.3)
  ..quadraticBezierTo(329.9, 0, 333.3, 0)
  ..quadraticBezierTo(336.8, 0, 339, 2.3)
  ..quadraticBezierTo(341.2, 4.7, 341.2, 8.1)
  ..close()
  ..moveTo(393.5, 100)
  ..quadraticBezierTo(382.1, 100, 373.8, 95.3)
  ..quadraticBezierTo(365.5, 90.5, 361, 82.4)
  ..quadraticBezierTo(356.5, 74.3, 356.5, 64)
  ..quadraticBezierTo(356.5, 52, 361.4, 43.5)
  ..quadraticBezierTo(366.3, 35.1, 374.1, 30.5)
  ..quadraticBezierTo(382, 26, 390.8, 26)
  ..quadraticBezierTo(397.6, 26, 403.7, 28.8)
  ..quadraticBezierTo(409.7, 31.6, 414.4, 36.5)
  ..quadraticBezierTo(419.1, 41.3, 421.8, 47.7)
  ..quadraticBezierTo(424.5, 54.1, 424.5, 61.3)
  ..quadraticBezierTo(424.4, 64.5, 422, 66.5)
  ..quadraticBezierTo(419.6, 68.5, 416.4, 68.5)
  ..lineTo(372.4, 68.5)
  ..quadraticBezierTo(373.1, 72.3, 374.9, 75.1)
  ..quadraticBezierTo(377.9, 80.1, 382.6, 82.7)
  ..quadraticBezierTo(387.3, 85.3, 392.7, 85.3)
  ..quadraticBezierTo(397.6, 85.3, 400.5, 84.5)
  ..quadraticBezierTo(403.5, 83.7, 405.3, 82.6)
  ..quadraticBezierTo(407.1, 81.5, 408.5, 80.7)
  ..quadraticBezierTo(410.9, 79.5, 413.1, 79.5)
  ..quadraticBezierTo(416, 79.5, 417.9, 81.5)
  ..quadraticBezierTo(419.9, 83.5, 419.9, 86.1)
  ..quadraticBezierTo(419.9, 89.7, 416.1, 92.7)
  ..quadraticBezierTo(412.7, 95.6, 406.4, 97.8)
  ..quadraticBezierTo(400.1, 100, 393.5, 100)
  ..close()
  ..moveTo(372.5, 55.2)
  ..lineTo(407.5, 55.2)
  ..lineTo(407.5, 54.3)
  ..quadraticBezierTo(407.2, 50.4, 404.7, 47.3)
  ..quadraticBezierTo(402.3, 44.3, 398.6, 42.5)
  ..quadraticBezierTo(394.9, 40.7, 390.8, 40.7)
  ..quadraticBezierTo(386.8, 40.7, 383.3, 41.7)
  ..quadraticBezierTo(379.9, 42.8, 377.3, 45.3)
  ..quadraticBezierTo(374.8, 47.9, 373.3, 52.1)
  ..quadraticBezierTo(372.8, 53.6, 372.5, 55.2)
  ..close();
