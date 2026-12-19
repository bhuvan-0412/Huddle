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
import '../../providers/session.dart';
import '../../widgets/common.dart';
import '../../widgets/pickup_sheet.dart';
import '../find/pin_map_screen.dart';

/// Posts a party, organised into three groups: Where, When and how, and Who
/// can join, with a live summary pinned above Create party.
class StartScreen extends ConsumerStatefulWidget {
  const StartScreen({super.key});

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
  bool _womenOnly = false;
  int _leaves = 10;
  int _eta = 0;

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
          note:
              'Only your party sees this exact point, unless you show it to '
              'everyone.',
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
    final dropErr = (to == null || place == null)
        ? 'Choose where the ride drops you.'
        : null;
    final fareErr = (fare == null || fare < 1)
        ? 'Enter the quoted fare.'
        : null;
    setState(() {
      _dropError = dropErr;
      _fareError = fareErr;
      _submitError = null;
    });
    if (dropErr != null) {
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
          womenOnly: _womenOnly,
          showExactDrop: _showExactDrop,
          quotedFare: fare!,
          leavesInMinutes: _leaves,
          etaMinutes: _eta,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _submitError = messageOf(error));
    }
  }

  String _hiddenAreaLabel(List<Area> areas) {
    final to = _to;
    if (to == null) return 'area';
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
    final isWoman = ref.watch(profileProvider).value?.gender == Gender.female;
    final seats = seatsOf(_vehicle);
    final fare = int.tryParse(_fare.text);
    final shareText = fare != null && fare >= 1
        ? '${rupees((fare * 100 / seats).ceil() / 100)} each if all $seats '
              'seats fill.'
        : 'What Uber, Ola, Rapido or an auto asks for the whole ride. '
              'It is split equally, and you can change it later.';

    return Scaffold(
      appBar: AppBar(title: const Text('Create a party')),
      body: PhoneWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            _GroupTitle('Where'),
            Material(
              color: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(18)),
                side: BorderSide(color: HuddleColors.edge),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => showPickupSheet(context, ref),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(Icons.directions_walk),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('From', style: text.bodySmall),
                            Text(place?.name ?? '', style: text.titleMedium),
                          ],
                        ),
                      ),
                      Text('Change', style: text.labelMedium),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              key: _dropKey,
              child: Field(
                label: 'Drop at',
                hint: 'One drop for everyone, with no stops on the way.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Material(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(18),
                        ),
                        side: BorderSide(
                          color: _dropError != null
                              ? errorColor
                              : HuddleColors.edge,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: _pickDrop,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              const Icon(Icons.flag_outlined),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _to == null
                                      ? 'Search or pin on the map'
                                      : _to!.name ??
                                            _to!.landmark?.name ??
                                            'Your pin on the map',
                                  style: _to == null
                                      ? text.bodyLarge!.copyWith(
                                          color: HuddleColors.muted,
                                        )
                                      : text.titleMedium,
                                ),
                              ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_dropError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _dropError!,
                        style: text.bodySmall!.copyWith(color: errorColor),
                      ),
                    ],
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Show exact drop point'),
                      subtitle: Text(
                        _showExactDrop
                            ? 'Everyone at this pickup can see it.'
                            : 'Others see "${_hiddenAreaLabel(areas)} area" '
                                  "and a rounded distance until they're in "
                                  'your party.',
                      ),
                      value: _showExactDrop,
                      onChanged: (v) => setState(() => _showExactDrop = v),
                    ),
                  ],
                ),
              ),
            ),
            const _GroupTitle('When and how'),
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
            Field(
              label: "I'll be there in",
              hint: 'Your own estimate. You can post from the metro.',
              child: MinutesPicker(
                options: [
                  for (final m in const [0, 5, 10, 15, 20, 30])
                    if (m <= _leaves) m,
                ],
                value: _eta,
                onChanged: (m) => setState(() => _eta = m),
              ),
            ),
            Field(
              label: 'Vehicle',
              child: SizedBox(
                width: double.infinity,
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
                  onSelectionChanged: (s) => setState(() => _vehicle = s.first),
                ),
              ),
            ),
            Container(
              key: _fareKey,
              child: Field(
                label: 'Quoted fare',
                hint: shareText,
                child: TextField(
                  controller: _fare,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
            const _GroupTitle('Who can join'),
            Field(
              label: 'Joining',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton(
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
                  if (isWoman)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Women only'),
                      subtitle: const Text(
                        'Hidden from everyone else. Gender is self-declared '
                        'for now.',
                      ),
                      value: _womenOnly,
                      onChanged: (v) => setState(() => _womenOnly = v),
                    ),
                ],
              ),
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
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          decoration: const BoxDecoration(
            color: HuddleColors.ground,
            border: Border(top: BorderSide(color: HuddleColors.edge)),
          ),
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
              ActionButton(label: 'Create party', onPressed: _post),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 16, 2, 10),
    child: Text(title, style: Theme.of(context).textTheme.titleLarge),
  );
}
