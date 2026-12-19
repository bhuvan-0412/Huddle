import 'dart:async';
import 'dart:math' as math;

import 'package:huddle_client/huddle_client.dart';

import '../../core/material.dart';
import '../../core/theme.dart';

/// The ways a phone can help the party spot each other.
enum SpotMode {
  colour('Colour', Icons.smartphone),
  blink('Blink', Icons.flare),
  sign('Name sign', Icons.badge_outlined),
  dance('Dance', Icons.celebration_outlined);

  const SpotMode(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// The colour a whole party shares at Meet.
GoColor goColorOf(PartyDetail detail) =>
    goPalette[(detail.colorIndex ?? 0) % goPalette.length];

/// Fills the phone so it can be held up at the pickup. Every phone in a party
/// uses the same colour, and blinks and hops at the same moment.
class SpotScreen extends StatefulWidget {
  const SpotScreen({super.key, required this.detail, required this.mode});

  final PartyDetail detail;
  final SpotMode mode;

  @override
  State<SpotScreen> createState() => _SpotScreenState();
}

class _SpotScreenState extends State<SpotScreen> {
  late SpotMode _mode = widget.mode;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (_mode == SpotMode.blink || _mode == SpotMode.dance) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final go = goColorOf(widget.detail);
    final still = MediaQuery.disableAnimationsOf(context);
    // Read from the clock, so phones side by side stay in step.
    final beat = still ? 0 : DateTime.now().millisecondsSinceEpoch % 1000;
    // One flash a second, well below the rate that can trigger seizures.
    final flip = _mode == SpotMode.blink && beat >= 500;
    final back = flip ? go.on : go.color;
    final front = flip ? go.color : go.on;
    final text = Theme.of(
      context,
    ).textTheme.apply(bodyColor: front, displayColor: front);
    return Scaffold(
      backgroundColor: back,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: front),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back to Meet'),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: switch (_mode) {
                    SpotMode.colour || SpotMode.blink => Center(
                      child: FittedBox(
                        child: Text(
                          'Look for\n${go.name.toLowerCase()}',
                          textAlign: TextAlign.center,
                          style: text.displaySmall,
                        ),
                      ),
                    ),
                    SpotMode.sign => _Sign(
                      widget.detail.me.shownName,
                      text.displaySmall!,
                    ),
                    SpotMode.dance => Semantics(
                      label: 'Dancing faces',
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _Dancers(
                          count: widget.detail.members.length.clamp(3, 6),
                          beat: beat / 1000,
                          body: front,
                          face: back,
                        ),
                      ),
                    ),
                  },
                ),
              ),
              Text(
                'Hold your phone up. Everyone in your party has '
                '${go.name.toLowerCase()}.',
                textAlign: TextAlign.center,
                style: text.bodyMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in SpotMode.values)
                    ChoiceChip(
                      avatar: Icon(
                        m.icon,
                        size: 18,
                        color: _mode == m ? Colors.white : HuddleColors.ink,
                      ),
                      label: Text(m.label),
                      selected: _mode == m,
                      onSelected: (_) => setState(() => _mode = m),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A name as large as the screen allows, like a driver's sign at an airport.
/// On an upright phone it runs along the long side.
class _Sign extends StatelessWidget {
  const _Sign(this.name, this.style);

  final String name;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) => RotatedBox(
      quarterTurns: box.maxHeight > box.maxWidth ? 1 : 0,
      child: SizedBox.expand(
        child: FittedBox(child: Text(name, style: style)),
      ),
    ),
  );
}

/// Round faces hopping one after another.
class _Dancers extends CustomPainter {
  const _Dancers({
    required this.count,
    required this.beat,
    required this.body,
    required this.face,
  });

  final int count;

  /// How far through the second it is, from 0 to 1.
  final double beat;
  final Color body;
  final Color face;

  @override
  void paint(Canvas canvas, Size size) {
    final perRow = size.width > size.height ? count : math.min(count, 3);
    final rows = (count / perRow).ceil();
    final cell = math.min(size.width / perRow, size.height / rows / 1.4);
    final r = cell * 0.38;
    final fill = Paint()..color = body;
    final eye = Paint()..color = face;
    final smile = Paint()
      ..color = face
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = r * 0.12;
    for (var i = 0; i < count; i++) {
      final row = i ~/ perRow;
      final inRow = math.min(perRow, count - row * perRow);
      final hop = math.sin(math.pi * ((beat + i / count) % 1));
      final centre = Offset(
        size.width / 2 + (i % perRow - (inRow - 1) / 2) * cell,
        size.height / 2 + (row - (rows - 1) / 2) * cell * 1.4 - hop * r * 0.8,
      );
      canvas
        ..drawCircle(centre, r, fill)
        ..drawCircle(centre + Offset(-r * 0.32, -r * 0.18), r * 0.1, eye)
        ..drawCircle(centre + Offset(r * 0.32, -r * 0.18), r * 0.1, eye)
        ..drawArc(
          Rect.fromCircle(center: centre, radius: r * 0.5),
          math.pi * 0.15,
          math.pi * 0.7,
          false,
          smile,
        );
    }
  }

  @override
  bool shouldRepaint(_Dancers old) =>
      old.beat != beat || old.count != count || old.body != body;
}
