import 'dart:math' as math;

import 'package:huddle_client/huddle_client.dart';

import '../core/format.dart';
import '../core/material.dart';
import '../core/theme.dart';
import 'common.dart';

/// How far out a party sits, from 0 (the middle) to 1 (the outer ring).
typedef RingScale = ({
  String centre,
  String inner,
  String outer,
  double Function(PartyView) at,
});

/// Minutes until leaving, around the pickup point.
RingScale timeScale(String centre, Iterable<PartyView> parties) {
  final latest = parties.fold(
    0,
    (most, p) => math.max(most, minutesUntil(p.leavesAt)),
  );
  final end = latest <= 10
      ? 10
      : latest <= 20
      ? 20
      : latest <= 30
      ? 30
      : 60;
  return (
    centre: centre,
    inner: '${end ~/ 2} min',
    outer: '$end min',
    at: (p) => minutesUntil(p.leavesAt) / end,
  );
}

/// Parties as discs on rings, with the same parties as a plain list one tap
/// away. Screen readers get the list straight away.
class PartyRings extends StatefulWidget {
  const PartyRings({
    super.key,
    required this.parties,
    this.scale,
    this.radiusM,
    required this.hint,
    required this.topLine,
    required this.bottomLine,
    required this.row,
  }) : assert((scale == null) != (radiusM == null), 'Use one of them');

  final List<PartyView> parties;
  final RingScale Function()? scale;

  /// Draws each drop where it really is around the rider's own stop, out to
  /// this many metres, instead of using [scale].
  final int? radiusM;

  /// Says what being near the middle means.
  final String hint;

  /// The two lines on a disc.
  final String Function(PartyView) topLine;
  final String Function(PartyView) bottomLine;

  /// A party with everything about it, for the list and under the rings.
  final Widget Function(PartyView) row;

  @override
  State<PartyRings> createState() => _PartyRingsState();
}

class _PartyRingsState extends State<PartyRings> {
  /// More discs than this would cover each other.
  static const _most = 6;

  bool? _list;
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final list = _list ?? MediaQuery.accessibleNavigationOf(context);
    final parties = widget.parties;
    final shown = parties.take(_most).toList();
    final picked = shown.firstWhere(
      (p) => p.id == _picked,
      orElse: () => shown.first,
    );
    final rest = parties.length - shown.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: false,
                icon: Icon(Icons.track_changes),
                label: Text('Rings'),
              ),
              ButtonSegment(
                value: true,
                icon: Icon(Icons.view_agenda_outlined),
                label: Text('List'),
              ),
            ],
            selected: {list},
            onSelectionChanged: (v) => setState(() => _list = v.first),
          ),
        ),
        if (list)
          for (final party in parties) ...[
            widget.row(party),
            const Divider(indent: 20, endIndent: 20),
          ]
        else ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              widget.hint,
              style: text.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
          // Minutes pass, so discs drift in by themselves.
          Ticking(
            builder: (_) => widget.radiusM == null
                ? _Field(
                    parties: shown,
                    scale: widget.scale!(),
                    picked: picked.id,
                    topLine: widget.topLine,
                    bottomLine: widget.bottomLine,
                    onPick: (id) => setState(() => _picked = id),
                  )
                : _DropRadar(
                    parties: shown,
                    radiusM: widget.radiusM!,
                    picked: picked.id,
                    topLine: widget.topLine,
                    bottomLine: widget.bottomLine,
                    onPick: (id) => setState(() => _picked = id),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Material(
              color: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(28)),
                side: BorderSide(color: HuddleColors.ink, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: widget.row(picked),
            ),
          ),
          if (rest > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextButton(
                onPressed: () => setState(() => _list = true),
                child: Text('See $rest more in the list'),
              ),
            ),
        ],
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.parties,
    required this.scale,
    required this.picked,
    required this.topLine,
    required this.bottomLine,
    required this.onPick,
  });

  static const _disc = 78.0;

  final List<PartyView> parties;
  final RingScale scale;
  final int picked;
  final String Function(PartyView) topLine;
  final String Function(PartyView) bottomLine;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = math.min(box.maxWidth, 420.0);
      final middle = size / 2;
      final outer = middle - _disc / 2 - 4;
      final inner = outer * 0.56;
      // Lowest id first, so a disc keeps its place when another appears.
      final ordered = [...parties]..sort((a, b) => a.id.compareTo(b.id));
      final spots = spread([
        for (final p in ordered)
          inner + (outer - inner) * scale.at(p).clamp(0.0, 1.0),
      ], _disc + 4);
      final still = MediaQuery.disableAnimationsOf(context);
      return Center(
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: RingsPainter(
                    radii: [outer, (outer + inner) / 2],
                    labels: [scale.outer, scale.inner],
                    labelStyle: Theme.of(context).textTheme.labelMedium!,
                  ),
                ),
              ),
              Center(
                child: CentreDisc(label: scale.centre, size: outer * 0.62),
              ),
              for (final (i, p) in ordered.indexed)
                AnimatedPositioned(
                  key: ValueKey(p.id),
                  duration: still
                      ? Duration.zero
                      : const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  left: middle + spots[i].dx - _disc / 2,
                  top: middle + spots[i].dy - _disc / 2,
                  width: _disc,
                  height: _disc,
                  child: _PartyDisc(
                    top: topLine(p),
                    bottom: bottomLine(p),
                    label: p.dropLabel,
                    picked: p.id == picked,
                    onTap: () => onPick(p.id),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// Places one point at each of [radii], turning each to wherever it is
/// furthest from those already placed. Keeps the bottom clear for labels.
List<Offset> spread(List<double> radii, double gap) {
  final placed = <Offset>[];
  for (final r in radii) {
    Offset? best;
    var bestRoom = -1.0;
    for (var step = 0; step < 36; step++) {
      // From the upper right, going round.
      final turn = -math.pi / 4 + step * math.pi / 18;
      if ((math.sin(turn) > 0.86)) continue;
      final spot = Offset.fromDirection(turn, r);
      final room = placed.fold(
        double.infinity,
        (least, other) => math.min(least, (spot - other).distance),
      );
      if (room > bestRoom + 0.01) {
        best = spot;
        bestRoom = room;
      }
    }
    placed.add(best!);
  }
  return placed;
}

/// Drops around the rider's own stop, to scale and in their real direction.
/// A small dot marks each drop and a line ties it to its party.
class _DropRadar extends StatelessWidget {
  const _DropRadar({
    required this.parties,
    required this.radiusM,
    required this.picked,
    required this.topLine,
    required this.bottomLine,
    required this.onPick,
  });

  static const _disc = 78.0;

  final List<PartyView> parties;
  final int radiusM;
  final int picked;
  final String Function(PartyView) topLine;
  final String Function(PartyView) bottomLine;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = math.min(box.maxWidth, 420.0);
      final middle = size / 2;
      final outer = middle - 16;
      // Lowest id first, so a disc keeps its place when another appears.
      final ordered = [...parties]..sort((a, b) => a.id.compareTo(b.id));
      final drops = [
        for (final p in ordered)
          dropOffset(p.dropDistanceM ?? 0, p.dropBearing ?? 0, radiusM, outer),
      ];
      final discs = callouts(drops, middle, _disc);
      final still = MediaQuery.disableAnimationsOf(context);
      return Center(
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: RingsPainter(
                    radii: [outer, outer / 2],
                    labels: [metres(radiusM), metres(radiusM ~/ 2)],
                    labelStyle: Theme.of(context).textTheme.labelMedium!,
                  ),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(painter: _Lines(drops, discs)),
              ),
              Center(
                child: Semantics(
                  label: 'Your stop',
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: HuddleColors.ink,
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.flag, size: 18, color: Colors.white),
                    ),
                  ),
                ),
              ),
              for (final (i, p) in ordered.indexed)
                AnimatedPositioned(
                  key: ValueKey(p.id),
                  duration: still
                      ? Duration.zero
                      : const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  left: middle + discs[i].dx - _disc / 2,
                  top: middle + discs[i].dy - _disc / 2,
                  width: _disc,
                  height: _disc,
                  child: _PartyDisc(
                    top: topLine(p),
                    bottom: bottomLine(p),
                    label:
                        '${p.dropLabel}, '
                        '${metres(p.dropDistanceM ?? 0)} from your stop',
                    picked: p.id == picked,
                    onTap: () => onPick(p.id),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// Where a drop sits around the middle, with north at the top.
Offset dropOffset(int distanceM, int bearing, int radiusM, double outer) =>
    Offset.fromDirection(
      (bearing - 90) * math.pi / 180,
      outer * (distanceM / radiusM).clamp(0.0, 1.0),
    );

/// Puts a disc beside each of [drops]: as near as it can be without covering
/// the middle, any drop, or another disc. All offsets are from the middle of a
/// square reaching [middle] each way.
List<Offset> callouts(List<Offset> drops, double middle, double disc) {
  final placed = <Offset>[];
  final reach = middle - disc / 2;
  for (final drop in drops) {
    final out = drop.distance < 1 ? -math.pi / 4 : drop.direction;
    Offset? best;
    var least = double.infinity;
    for (var gap = disc / 2 + 8; gap < middle * 2; gap += 10) {
      for (var step = 0; step < 24; step++) {
        final turn = (step.isEven ? 1 : -1) * ((step + 1) ~/ 2) * math.pi / 12;
        final raw = drop + Offset.fromDirection(out + turn, gap);
        final spot = Offset(
          raw.dx.clamp(-reach, reach),
          raw.dy.clamp(-reach, reach),
        );
        // Anything covered costs far more than being further away.
        var cost = (spot - drop).distance + turn.abs() * 4;
        double under(double room, double need) =>
            room >= need ? 0 : (need - room) * 50;
        cost += under(spot.distance, disc / 2 + 18);
        for (final d in drops) {
          cost += under((spot - d).distance, disc / 2 + 6);
        }
        for (final p in placed) {
          cost += under((spot - p).distance, disc + 4);
        }
        if (cost < least - 0.01) {
          least = cost;
          best = spot;
        }
      }
    }
    placed.add(best!);
  }
  return placed;
}

class _Lines extends CustomPainter {
  const _Lines(this.drops, this.discs);

  final List<Offset> drops;
  final List<Offset> discs;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final line = Paint()
      ..color = HuddleColors.ink
      ..strokeWidth = 2;
    for (final (i, drop) in drops.indexed) {
      canvas
        ..drawLine(centre + drop, centre + discs[i], line)
        ..drawCircle(centre + drop, 7, Paint()..color = Colors.white)
        ..drawCircle(centre + drop, 5, Paint()..color = HuddleColors.red);
    }
  }

  @override
  bool shouldRepaint(_Lines old) =>
      old.drops.join() != drops.join() || old.discs.join() != discs.join();
}

class _PartyDisc extends StatelessWidget {
  const _PartyDisc({
    required this.top,
    required this.bottom,
    required this.label,
    required this.picked,
    required this.onTap,
  });

  final String top;
  final String bottom;
  final String label;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final on = picked ? Colors.white : HuddleColors.ink;
    return Semantics(
      button: true,
      selected: picked,
      label: '$label, $top, $bottom',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: picked ? HuddleColors.ink : Colors.white,
        shape: const CircleBorder(
          side: BorderSide(color: HuddleColors.ink, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(9),
            // Larger text settings shrink to fit; the row below grows instead.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    top,
                    style: text.titleLarge!.copyWith(color: on, height: 1.1),
                  ),
                  Text(
                    bottom,
                    style: text.labelMedium!.copyWith(color: on, height: 1.1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The place everyone is drawn around.
class CentreDisc extends StatelessWidget {
  const CentreDisc({
    super.key,
    required this.label,
    required this.size,
    this.color = HuddleColors.lilac,
    this.on = HuddleColors.ink,
  });

  final String label;
  final double size;
  final Color color;
  final Color on;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: const EdgeInsets.all(8),
    alignment: Alignment.center,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 96),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.labelMedium!.copyWith(color: on, height: 1.15),
        ),
      ),
    ),
  );
}

/// Dashed rings, largest first, each with what it stands for at the bottom.
class RingsPainter extends CustomPainter {
  const RingsPainter({
    required this.radii,
    this.labels = const [],
    this.labelStyle,
    this.line = const Color(0xFF6E8A7C),
    this.fills = const [Color(0xFFEBE2FF), Color(0xFFE0D2FF)],
  });

  final List<double> radii;
  final List<String> labels;
  final TextStyle? labelStyle;
  final Color line;
  final List<Color> fills;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = line;
    for (final (i, r) in radii.indexed) {
      if (i < fills.length) {
        canvas.drawCircle(centre, r, Paint()..color = fills[i]);
      }
      final dashes = (r * math.pi / 6).round();
      final step = 2 * math.pi / dashes;
      for (var d = 0; d < dashes; d++) {
        canvas.drawArc(
          Rect.fromCircle(center: centre, radius: r),
          d * step,
          step * 0.45,
          false,
          stroke,
        );
      }
    }
    for (final (i, label) in labels.indexed) {
      final words = TextPainter(
        text: TextSpan(text: label, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      final at = centre + Offset(-words.width / 2, radii[i] - words.height / 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          (at & words.size).inflate(5),
          const Radius.circular(20),
        ),
        Paint()..color = HuddleColors.ground,
      );
      words.paint(canvas, at);
      words.dispose();
    }
  }

  @override
  bool shouldRepaint(RingsPainter old) =>
      old.radii.join() != radii.join() ||
      old.labels.join() != labels.join() ||
      old.line != line;
}

/// Who has reached the pickup: people who are here stand inside the ring,
/// everyone else is still outside it.
class MeetRings extends StatelessWidget {
  const MeetRings({super.key, required this.detail});

  final PartyDetail detail;

  @override
  Widget build(BuildContext context) {
    bool here(PublicMember m) => m.isLeader || m.status == MemberStatus.here;
    final members = [...detail.members]..sort((a, b) => a.id.compareTo(b.id));
    final waiting = [
      for (final m in members)
        if (!here(m)) m.shownName,
    ];
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: waiting.isEmpty
          ? 'Everyone is here'
          : 'Not here yet: ${waiting.join(', ')}',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final size = math.min(box.maxWidth, 340.0);
          const disc = 72.0;
          final outer = size / 2 - disc / 2;
          // Near enough to touch the middle without covering it.
          const inner = 70.0;
          final still = MediaQuery.disableAnimationsOf(context);
          return Center(
            child: SizedBox.square(
              dimension: size,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: RingsPainter(
                        radii: [outer, inner + disc / 2 - 4],
                        line: HuddleColors.ink,
                        fills: const [],
                      ),
                    ),
                  ),
                  Center(
                    child: Icon(
                      Icons.location_on,
                      size: 52,
                      color: HuddleColors.ink,
                    ),
                  ),
                  for (final (i, m) in members.indexed)
                    _member(
                      context,
                      m,
                      here(m),
                      Offset.fromDirection(
                        -math.pi / 2 + i * 2 * math.pi / members.length,
                        here(m) ? inner : outer,
                      ),
                      size / 2 - disc / 2,
                      disc,
                      still,
                      text,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _member(
    BuildContext context,
    PublicMember m,
    bool here,
    Offset spot,
    double origin,
    double disc,
    bool still,
    TextTheme text,
  ) => AnimatedPositioned(
    key: ValueKey(m.id),
    duration: still ? Duration.zero : const Duration(milliseconds: 700),
    curve: Curves.easeOutCubic,
    left: origin + spot.dx,
    top: origin + spot.dy,
    width: disc,
    height: disc,
    child: Container(
      padding: const EdgeInsets.all(7),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        // Solid once here, only an outline until then.
        color: here ? HuddleColors.ink : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: HuddleColors.ink, width: 3),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _ringName(m),
              style: text.labelLarge!.copyWith(
                color: here ? Colors.white : HuddleColors.ink,
              ),
            ),
            Text(
              here ? 'here' : 'coming',
              style: text.labelMedium!.copyWith(
                color: here ? Colors.white : HuddleColors.ink,
                height: 1,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Three people inside one ring.
class HuddleMark extends StatelessWidget {
  const HuddleMark({super.key, this.size = 168});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: RingsPainter(
                radii: [size / 2 - 2],
                line: HuddleColors.ink,
                fills: const [HuddleColors.lilac],
              ),
            ),
          ),
          for (var i = 0; i < 3; i++)
            Align(
              alignment: Alignment(
                0.6 * math.cos(-math.pi / 2 + i * 2 * math.pi / 3),
                0.6 * math.sin(-math.pi / 2 + i * 2 * math.pi / 3),
              ),
              child: Container(
                width: size * 0.27,
                height: size * 0.27,
                decoration: const BoxDecoration(
                  color: HuddleColors.ink,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// The ride is over: the dashed ring closes and everyone who rode sits on it.
class ClosedRing extends StatelessWidget {
  const ClosedRing({
    super.key,
    required this.members,
    required this.top,
    required this.amount,
  });

  final List<PublicMember> members;
  final String top;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final riders = [...members]..sort((a, b) => a.id.compareTo(b.id));
    return Semantics(
      label: '$top $amount',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final size = math.min(box.maxWidth, 320.0);
          const disc = 68.0;
          final radius = size / 2 - disc / 2;
          return Center(
            child: TweenAnimationBuilder(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 1400),
              curve: Curves.easeInOutCubic,
              builder: (_, t, _) => SizedBox.square(
                dimension: size,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _Closing(radius, t),
                      ),
                    ),
                    Center(
                      child: SizedBox(
                        width: (radius - disc / 2) * 1.6,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            children: [
                              Text(
                                top,
                                style: text.titleLarge,
                              ),
                              Text(
                                amount,
                                style: text.displaySmall!.copyWith(
                                  fontSize: 60,
                                  height: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    for (final (i, m) in riders.indexed)
                      _rider(text, m, i / riders.length, t, size, disc, radius),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _rider(
    TextTheme text,
    PublicMember m,
    double place,
    double t,
    double size,
    double disc,
    double radius,
  ) {
    // Everyone starts together at the top and goes round to their own place.
    final spot = Offset.fromDirection(
      -math.pi / 2 + 2 * math.pi * place * t,
      radius,
    );
    return Positioned(
      left: size / 2 + spot.dx - disc / 2,
      top: size / 2 + spot.dy - disc / 2,
      width: disc,
      height: disc,
      child: Container(
        padding: const EdgeInsets.all(8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: HuddleColors.ink, width: 3),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _ringName(m),
            style: text.labelLarge,
          ),
        ),
      ),
    );
  }
}

/// Display name inside Meet and saving rings. Strips the "Practice " prefix
/// so pretend riders appear as Asha and Ravi instead of Practice.
String _ringName(PublicMember m) {
  if (m.isMe) return 'You';
  final name = m.practice && m.shownName.startsWith('Practice ')
      ? m.shownName.substring('Practice '.length)
      : m.shownName;
  return name.split(' ').first;
}

class _Closing extends CustomPainter {
  const _Closing(this.radius, this.t);

  final double radius;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    canvas.drawCircle(centre, radius, Paint()..color = HuddleColors.lilac);
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: radius),
      -math.pi / 2,
      2 * math.pi * t,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = HuddleColors.ink,
    );
  }

  @override
  bool shouldRepaint(_Closing old) => old.t != t || old.radius != radius;
}
