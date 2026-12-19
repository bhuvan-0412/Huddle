import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:latlong2/latlong.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/party.dart';
import '../../providers/places.dart';
import '../../providers/rider.dart';
import '../../widgets/common.dart';
import '../../widgets/pickup_sheet.dart';
import '../../widgets/rider_sheet.dart';
import '../find/pin_map_screen.dart';

/// Posts a party in four short boxes: Where, Who, When, and Ride, with a live
/// summary pinned above the button.
class StartScreen extends ConsumerStatefulWidget {
  const StartScreen({
    super.key,
    this.womenOnly = false,
    this.practice = false,
  });

  /// Starts with Women only switched on.
  final bool womenOnly;

  /// Two pretend riders join, and nobody else sees it.
  final bool practice;

  @override
  ConsumerState<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends ConsumerState<StartScreen> {
  final _fare = TextEditingController();
  final _dropKey = GlobalKey();
  final _fareKey = GlobalKey();

  late Spot? _to = ref.read(destinationProvider);
  bool _showExactDrop = false;
  VehicleType _vehicle = VehicleType.auto;
  JoinMode _joinMode = JoinMode.instant;
  late bool _womenOnly = widget.womenOnly;
  int _leaves = 10;
  int _eta = 0;

  String? _pickupError;
  String? _dropError;
  String? _fareError;
  String? _submitError;

  @override
  void dispose() {
    _fare.dispose();
    super.dispose();
  }

  Future<void> _pickDrop() async {
    final pin = await Navigator.of(context).push<Spot>(
      MaterialPageRoute(
        builder: (_) => PinMapScreen(
          note: 'Only your party sees this spot.',
          start: _to,
        ),
      ),
    );
    if (pin != null) {
      setState(() {
        _to = pin;
        _dropError = null;
      });
    }
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: MediaQuery.disableAnimationsOf(ctx)
          ? Duration.zero
          : const Duration(milliseconds: 250),
      alignment: 0.2,
    );
  }

  Future<void> _post() async {
    final to = _to;
    final place = ref.read(pickupProvider).value;
    final fare = int.tryParse(_fare.text);
    final pickupErr = place == null ? 'Choose a pickup.' : null;
    final dropErr = to == null ? 'Choose a drop.' : null;
    final fareErr = (fare == null || fare < 1) ? 'Enter the fare.' : null;
    setState(() {
      _pickupError = pickupErr;
      _dropError = dropErr;
      _fareError = fareErr;
      _submitError = null;
    });
    if (pickupErr != null || dropErr != null) {
      _scrollTo(_dropKey);
      return;
    }
    if (fareErr != null) {
      _scrollTo(_fareKey);
      return;
    }
    try {
      final notifier = ref.read(partyProvider.notifier);
      notifier.open(
        await client.party.create(
          placeId: place!.id!,
          dropLat: to!.lat,
          dropLng: to.lng,
          vehicle: _vehicle,
          joinMode: _joinMode,
          womenOnly: _womenOnly && ref.read(womenOnlyProvider).allowed,
          rider: widget.practice ? null : ref.read(riderProvider),
          practice: widget.practice,
          showExactDrop: _showExactDrop,
          quotedFare: fare!,
          leavesInMinutes: _leaves,
          etaMinutes: _eta,
        ),
      );
      // The app closes this page itself when the party opens.
    } catch (error) {
      if (mounted) setState(() => _submitError = messageOf(error));
    }
  }

  String _hiddenAreaLabel(List<Area> areas) {
    final to = _to!;
    if (to.landmark != null) return to.landmark!.locality;
    if (areas.isEmpty) return 'Hyderabad';
    const dist = Distance();
    final target = LatLng(to.lat, to.lng);
    final nearest = areas.reduce(
      (a, b) =>
          dist.as(LengthUnit.Meter, target, LatLng(a.lat, a.lng)) <=
              dist.as(LengthUnit.Meter, target, LatLng(b.lat, b.lng))
          ? a
          : b,
    );
    return nearest.locality;
  }

  String _summaryLine() {
    final seats = seatsOf(_vehicle);
    final drop = _to?.name ?? _to?.landmark?.name ?? 'drop point';
    final leavesAt = DateTime.now().add(Duration(minutes: _leaves));
    final fare = int.tryParse(_fare.text);
    if (fare == null || fare < 1) {
      return '${vehicleName(_vehicle)} to $drop at ${clock(leavesAt)}';
    }
    final each = (fare * 100 / seats).ceil() / 100;
    return '${vehicleName(_vehicle)} to $drop at ${clock(leavesAt)}, '
        '${rupees(fare)}. ${rupees(each)} each if full.';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final errorColor = Theme.of(context).colorScheme.error;
    final place = ref.watch(pickupProvider).value;
    final areas = ref.watch(areasProvider).value ?? const [];
    final mayWomenOnly =
        ref.watch(womenOnlyProvider).allowed && !widget.practice;
    final seats = seatsOf(_vehicle);
    final fare = int.tryParse(_fare.text);
    final shareText = fare != null && fare >= 1
        ? '${rupees((fare * 100 / seats).ceil() / 100)} each if full.'
        : 'For the whole ride. Split equally.';

    return Scaffold(
      appBar: PhoneBar(
        title: Text(
          widget.practice
              ? 'Practice ride'
              : _womenOnly && mayWomenOnly
              ? 'Women-only party'
              : 'Create a party',
        ),
      ),
      body: PhoneWidth(
        // Not lazy, so an error can always scroll its box back into view.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Section(
                key: _dropKey,
                title: 'Where',
                children: [
                  TripRow(
                    icon: Icons.trip_origin,
                    label: 'From',
                    value: place?.name ?? 'Choose a pickup',
                    empty: place == null,
                    error: place == null ? _pickupError : null,
                    onTap: () => showPickupSheet(context, ref),
                  ),
                  const Divider(indent: 54),
                  TripRow(
                    icon: Icons.flag,
                    label: 'Drop',
                    value: _to == null
                        ? 'Search or pin a place'
                        : _to!.name ??
                              _to!.landmark?.name ??
                              'Your pin on the map',
                    empty: _to == null,
                    error: _dropError,
                    onTap: _pickDrop,
                  ),
                  if (!widget.practice) ...[
                    const Divider(indent: 54),
                    SwitchListTile(
                      title: const Text('Show exact drop'),
                      subtitle: Text(
                        _showExactDrop
                            ? 'Everyone nearby can see it.'
                            : _to == null
                            ? 'Others see only the area.'
                            : 'Others see "${_hiddenAreaLabel(areas)} area".',
                      ),
                      value: _showExactDrop,
                      onChanged: (v) => setState(() => _showExactDrop = v),
                    ),
                  ],
                ],
              ),
              if (!widget.practice)
                Section(
                  title: 'Who',
                  children: [
                    const RiderRow(),
                    const Divider(),
                    _Inset(
                      Field(
                        label: 'Joining',
                        child: SegmentedButton(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: JoinMode.instant,
                              label: Text('Anyone who fits'),
                            ),
                            ButtonSegment(
                              value: JoinMode.approve,
                              label: Text('I approve each'),
                            ),
                          ],
                          selected: {_joinMode},
                          onSelectionChanged: (s) =>
                              setState(() => _joinMode = s.first),
                        ),
                      ),
                    ),
                    if (mayWomenOnly) ...[
                      const Divider(),
                      SwitchListTile(
                        title: const Text('Women only'),
                        subtitle: const Text('Only women can ride.'),
                        value: _womenOnly,
                        onChanged: (v) => setState(() => _womenOnly = v),
                      ),
                    ],
                  ],
                ),
              Section(
                title: 'When',
                children: [
                  _Inset(
                    Field(
                      label: 'Leave in',
                      child: MinutesPicker(
                        options: const [5, 10, 15, 20, 30],
                        exact: true,
                        value: _leaves,
                        onChanged: (m) => setState(() {
                          _leaves = m;
                          if (_eta > m) _eta = m;
                        }),
                      ),
                    ),
                  ),
                  const Divider(),
                  _Inset(
                    Field(
                      label: "I'll be there in",
                      child: MinutesPicker(
                        options: [
                          for (final m in const [0, 5, 10, 15, 20, 30])
                            if (m <= _leaves) m,
                        ],
                        value: _eta,
                        onChanged: (m) => setState(() => _eta = m),
                      ),
                    ),
                  ),
                ],
              ),
              Section(
                title: 'Ride',
                children: [
                  _Inset(
                    Field(
                      label: 'Vehicle',
                      child: SegmentedButton(
                        showSelectedIcon: false,
                        segments: [
                          for (final v in VehicleType.values)
                            ButtonSegment(
                              value: v,
                              label: Text('${vehicleName(v)} (${seatsOf(v)})'),
                            ),
                        ],
                        selected: {_vehicle},
                        onSelectionChanged: (s) =>
                            setState(() => _vehicle = s.first),
                      ),
                    ),
                  ),
                  const Divider(),
                  _Inset(
                    key: _fareKey,
                    Field(
                      label: 'Quoted fare',
                      hint: shareText,
                      child: TextField(
                        controller: _fare,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) => setState(() {
                          _fareError = null;
                          _submitError = null;
                        }),
                        decoration: InputDecoration(
                          labelText: 'Fare',
                          prefixText: '₹ ',
                          errorText: _fareError,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_submitError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _submitError!,
                  style: text.bodySmall!.copyWith(color: errorColor),
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          decoration: const BoxDecoration(
            color: HuddleColors.ground,
            border: Border(top: BorderSide(color: HuddleColors.edge)),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _summaryLine(),
                    style: text.bodySmall!.copyWith(
                      color: HuddleColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  ActionButton(
                    label: widget.practice ? 'Start practice' : 'Create party',
                    onPressed: _post,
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

/// Room around a field inside a [Section]. The field brings its own bottom.
class _Inset extends StatelessWidget {
  const _Inset(this.child, {super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 0), child: child);
}
