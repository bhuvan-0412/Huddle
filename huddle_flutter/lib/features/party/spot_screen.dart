import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:torch_light/torch_light.dart';

import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../core/web_torch_stub.dart'
    if (dart.library.js_interop) '../../core/web_torch.dart';
import '../../providers/party.dart';
import '../../widgets/common.dart';
import 'go_view.dart';

/// The ways a phone can help the party spot each other.
enum SpotMode {
  colour('Colour', Icons.smartphone),
  blink('Blink', Icons.flare),
  sign('Name sign', Icons.badge_outlined),
  dance('Dance', Icons.celebration_outlined),
  flashlight('Flashlight', Icons.flashlight_on_outlined);

  const SpotMode(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Thin wrapper around `torch_light`, and the browser's own way to reach the
/// light, so tests can verify flashlight rules
/// without camera hardware.
class TorchController {
  const TorchController();

  Future<bool> isAvailable() async {
    if (kIsWeb) return webTorchMaybe();
    try {
      return await TorchLight.isTorchAvailable();
    } catch (_) {
      return false;
    }
  }

  /// Gets the light ready, which makes a browser ask for the camera. Says what
  /// to tell the person if it can't be used.
  Future<String?> prepare() async {
    if (!kIsWeb) return null;
    return switch (await webTorchStart()) {
      '' => null,
      'denied' =>
        'Camera access is off, so the flashlight stays off. Blink works '
            'without it.',
      _ =>
        "This browser can't use the flashlight. Try Chrome on Android, or use "
            'Blink.',
    };
  }

  /// Gives the camera back once flashing ends.
  void release() {
    if (kIsWeb) webTorchStop();
  }

  Future<void> enable() async {
    if (kIsWeb) return webTorchSet(true);
    try {
      await TorchLight.enableTorch();
    } catch (_) {
      // Ignore hardware errors on unsupported/busy torches.
    }
  }

  Future<void> disable() async {
    if (kIsWeb) return webTorchSet(false);
    try {
      await TorchLight.disableTorch();
    } catch (_) {
      // Ignore hardware errors when turning off.
    }
  }
}

final torchControllerProvider = Provider<TorchController>(
  (ref) => const TorchController(),
);

final torchAvailableProvider = FutureProvider<bool>(
  (ref) => ref.watch(torchControllerProvider).isAvailable(),
);

/// Maximum time the flashlight may run before shutting off automatically.
const maxFlashlightDuration = Duration(seconds: 60);

/// Browsers switch the light more slowly than apps, so they flash at half the
/// speed. Otherwise short flashes would be lost.
const flashUnitMs = kIsWeb ? 500 : 250;

/// Returns whether the torch should be ON at [nowMs] for a server-chosen
/// pattern of short (`.`) and long (`-`) flashes.
///
/// With the default unit of 250 ms:
/// - `.` = 250 ms ON + 250 ms OFF (2 flashes/sec max)
/// - `-` = 750 ms ON + 250 ms OFF (1 flash/sec)
/// - 500 ms OFF pause between repeats
bool flashIsOn(String pattern, int nowMs, {int unitMs = 250}) {
  final clean = pattern.isEmpty ? '..-' : pattern;
  final segments = <(int ms, bool on)>[];
  var total = 0;
  for (final code in clean.codeUnits) {
    final onUnits = code == 45 ? 3 : 1; // '-' is 45
    segments.add((onUnits * unitMs, true));
    segments.add((unitMs, false));
    total += (onUnits + 1) * unitMs;
  }
  segments.add((2 * unitMs, false));
  total += 2 * unitMs;

  var t = nowMs % total;
  if (t < 0) t += total;
  for (final (ms, on) in segments) {
    if (t < ms) return on;
    t -= ms;
  }
  return false;
}

/// The pattern in words, for people who want to look out for it.
String flashInWords(String pattern) => (pattern.isEmpty ? '..-' : pattern)
    .split('')
    .map((c) => c == '-' ? 'long' : 'short')
    .join(', ');

/// The colour a whole party shares at Meet.
GoColor goColorOf(PartyDetail detail) =>
    goPalette[(detail.colorIndex ?? 0) % goPalette.length];

/// Fills the phone so it can be held up at the pickup. Every phone in a party
/// uses the same colour, and blinks, hops, and flashes at the same moment.
class SpotScreen extends ConsumerStatefulWidget {
  const SpotScreen({super.key, required this.detail, required this.mode});

  final PartyDetail detail;
  final SpotMode mode;

  @override
  ConsumerState<SpotScreen> createState() => _SpotScreenState();
}

class _SpotScreenState extends ConsumerState<SpotScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late SpotMode _mode = widget.mode;
  late final Timer _timer;
  late final AnimationController _pulse;
  Timer? _autoStop;
  bool _flashArmed = false;
  bool _preparing = false;
  String? _torchProblem;
  bool _torchOn = false;
  int _lastHereCount = 0;
  late final TorchController _torch;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Read now, because dispose needs it and can't use ref.
    _torch = ref.read(torchControllerProvider);
    _lastHereCount = _hereCount(widget.detail);
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _timer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (!mounted) return;
      if (_mode == SpotMode.blink || _mode == SpotMode.dance) {
        setState(() {});
      } else if (_mode == SpotMode.flashlight && _flashArmed) {
        _syncTorch();
      }
    });
  }

  int _hereCount(PartyDetail detail) =>
      detail.members.where((m) => m.status == MemberStatus.here).length;

  void _onCheckInIncrease(int nextCount) {
    if (nextCount > _lastHereCount) {
      HapticFeedback.vibrate();
      if (!MediaQuery.disableAnimationsOf(context)) {
        _pulse.forward(from: 0);
      }
    }
    _lastHereCount = nextCount;
  }

  Future<void> _startFlashlight() async {
    if (_preparing) return;
    setState(() {
      _preparing = true;
      _torchProblem = null;
    });
    final problem = await _torch.prepare();
    if (!mounted || _mode != SpotMode.flashlight) {
      _torch.release();
      _preparing = false;
      return;
    }
    setState(() {
      _preparing = false;
      _torchProblem = problem;
      _flashArmed = problem == null;
    });
    if (problem != null) return;
    _autoStop?.cancel();
    _autoStop = Timer(maxFlashlightDuration, () {
      if (mounted) _stopFlashlight();
    });
    _syncTorch();
  }

  void _stopFlashlight() {
    _autoStop?.cancel();
    _autoStop = null;
    if (_torchOn) {
      _torchOn = false;
      unawaited(_torch.disable());
    }
    _torch.release();
    if (mounted && _flashArmed) {
      setState(() => _flashArmed = false);
    } else {
      _flashArmed = false;
    }
  }

  void _syncTorch() {
    final detail = _currentDetail();
    final pattern = detail.flashPattern ?? '..-';
    final shouldBeOn = flashIsOn(
      pattern,
      DateTime.now().millisecondsSinceEpoch,
      unitMs: flashUnitMs,
    );
    if (shouldBeOn == _torchOn) return;
    _torchOn = shouldBeOn;
    unawaited(shouldBeOn ? _torch.enable() : _torch.disable());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The browser's own camera question can make the app look inactive.
    if (state != AppLifecycleState.resumed && !_preparing) {
      _stopFlashlight();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer.cancel();
    _autoStop?.cancel();
    if (_torchOn) {
      _torchOn = false;
      unawaited(_torch.disable());
    }
    _torch.release();
    _pulse.dispose();
    super.dispose();
  }

  PartyDetail _currentDetail() {
    final live = ref.read(partyProvider).value;
    if (live != null && live.party.id == widget.detail.party.id) return live;
    return widget.detail;
  }

  void _selectMode(SpotMode next) {
    if (next == _mode) return;
    if (_mode == SpotMode.flashlight) _stopFlashlight();
    setState(() => _mode = next);
  }

  @override
  Widget build(BuildContext context) {
    final live = ref.watch(partyProvider).value;
    final detail = (live != null && live.party.id == widget.detail.party.id)
        ? live
        : widget.detail;
    final hereCount = _hereCount(detail);
    final total = detail.members.length;
    final allHere = total > 0 && hereCount == total;
    final me = detail.me;
    final meHere = me.status == MemberStatus.here;
    final isGoing = detail.party.status == PartyStatus.going;
    final shareText = rupees(detail.share);
    final checkInLabel = me.bookedBy != null
        ? (meHere
              ? '${me.shownName} is checked in'
              : '${me.shownName} is here, and $shareText is fine')
        : (meHere ? "You're checked in" : "I'm here, and $shareText is fine");

    if (hereCount != _lastHereCount) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onCheckInIncrease(hereCount);
      });
    }

    final torchAvailable = ref.watch(torchAvailableProvider).value ?? false;
    final modes = [
      for (final m in SpotMode.values)
        if (m != SpotMode.flashlight || torchAvailable) m,
    ];
    final activeMode = _mode == SpotMode.flashlight && !torchAvailable
        ? SpotMode.colour
        : _mode;

    final go = goColorOf(detail);
    final still = MediaQuery.disableAnimationsOf(context);
    // Read from the clock, so phones side by side stay in step.
    final beat = still ? 0 : DateTime.now().millisecondsSinceEpoch % 1000;
    // One flash a second, well below the rate that can trigger seizures.
    final flip = activeMode == SpotMode.blink && beat >= 500;
    final back = flip ? go.on : go.color;
    final front = flip ? go.color : go.on;
    final text = Theme.of(
      context,
    ).textTheme.apply(bodyColor: front, displayColor: front);

    return Scaffold(
      backgroundColor: back,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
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
                        AnimatedBuilder(
                          animation: _pulse,
                          builder: (_, child) {
                            final scale =
                                1.0 + 0.14 * math.sin(math.pi * _pulse.value);
                            return Transform.scale(scale: scale, child: child);
                          },
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              allHere
                                  ? "Everyone's here"
                                  : '$hereCount of $total here',
                              style: text.titleLarge,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        height: (constraints.maxHeight - 280).clamp(160, 420),
                        child: switch (activeMode) {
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
                            me.shownName,
                            text.displaySmall!,
                          ),
                          SpotMode.dance => Semantics(
                            label: 'Dancing faces',
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: _Dancers(
                                count: total.clamp(3, 6),
                                beat: beat / 1000,
                                body: front,
                                face: back,
                              ),
                            ),
                          ),
                          SpotMode.flashlight => Center(
                            // Scrolls on a short phone with large text.
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _flashArmed
                                        ? Icons.flashlight_on
                                        : Icons.flashlight_off,
                                    size: 64,
                                    color: front,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Flashing light',
                                    style: text.headlineMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _torchProblem ??
                                        (_flashArmed
                                            ? 'Flashing with your party. Stops after 60 s.'
                                            : 'Your party flashes '
                                                  '${flashInWords(detail.flashPattern ?? '')}.'
                                                  '${kIsWeb ? ' Your browser will ask for the camera, because it controls the light. No picture is taken.' : ''}'),
                                    style: text.bodyMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  if (_flashArmed)
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: front,
                                        side: BorderSide(
                                          color: front,
                                          width: 2,
                                        ),
                                      ),
                                      onPressed: _stopFlashlight,
                                      child: const Text('Stop flashlight'),
                                    )
                                  else
                                    FilledButton(
                                      style: FilledButton.styleFrom(
                                        backgroundColor: front,
                                        foregroundColor: back,
                                      ),
                                      onPressed: _preparing
                                          ? null
                                          : _startFlashlight,
                                      child: Text(
                                        _torchProblem == null
                                            ? 'Start flashlight'
                                            : 'Try again',
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        },
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isGoing && me.status != MemberStatus.requested) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: SizedBox(
                              width: double.infinity,
                              child: ActionButton(
                                label: checkInLabel,
                                icon: meHere ? Icons.check : null,
                                onPressed: meHere
                                    ? null
                                    : () => checkInWithLocation(
                                        context,
                                        ref,
                                        detail,
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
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
                            for (final m in modes)
                              ChoiceChip(
                                avatar: Icon(
                                  m.icon,
                                  size: 18,
                                  color: activeMode == m
                                      ? Colors.white
                                      : HuddleColors.ink,
                                ),
                                label: Text(m.label),
                                selected: activeMode == m,
                                onSelected: (_) => _selectMode(m),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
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
