import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../providers/party.dart';
import '../../providers/places.dart';
import '../../providers/session.dart';
import '../../widgets/common.dart';
import '../../widgets/spot_picker.dart';

/// Posts a party. Everything but the landmark has a sensible default.
class StartScreen extends ConsumerStatefulWidget {
  const StartScreen({super.key});

  @override
  ConsumerState<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends ConsumerState<StartScreen> {
  final _fare = TextEditingController();
  late Spot? _to = ref.read(destinationProvider);
  bool _showExactDrop = false;
  VehicleType _vehicle = VehicleType.auto;
  JoinMode _joinMode = JoinMode.instant;
  bool _womenOnly = false;
  int _leaves = 10;
  int _eta = 0;

  @override
  void dispose() {
    _fare.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    final to = _to;
    final place = ref.read(pickupProvider).value;
    if (to == null || place == null) {
      throw HuddleException(message: 'Choose where the ride drops you.');
    }
    final fare = int.tryParse(_fare.text);
    if (fare == null) {
      throw HuddleException(message: 'Enter the quoted fare.');
    }
    final notifier = ref.read(partyProvider.notifier);
    notifier.open(
      await client.party.create(
        placeId: place.id!,
        dropLat: to.lat,
        dropLng: to.lng,
        vehicle: _vehicle,
        joinMode: _joinMode,
        womenOnly: _womenOnly,
        showExactDrop: _showExactDrop,
        quotedFare: fare,
        leavesInMinutes: _leaves,
        etaMinutes: _eta,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final place = ref.watch(pickupProvider).value;
    final isWoman = ref.watch(profileProvider).value?.gender == Gender.female;
    return Scaffold(
      appBar: AppBar(title: const Text('Create a party')),
      body: PhoneWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('From ${place?.name ?? ''}', style: text.titleMedium),
            const SizedBox(height: 20),
            Field(
              label: 'Drop at',
              hint: 'One drop for everyone, with no stops on the way.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SpotPicker(
                    value: _to,
                    onChanged: (spot) => setState(() => _to = spot),
                    pinNote:
                        'Only your party sees this exact point, unless you show it to everyone.',
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show exact drop point'),
                    subtitle: Text(
                      _showExactDrop
                          ? 'Everyone at this pickup can see it.'
                          : 'Others see "${_to?.landmark?.locality ?? 'Kondapur'} '
                                'area" and a rounded distance until they\'re '
                                'in your party.',
                    ),
                    value: _showExactDrop,
                    onChanged: (v) => setState(() => _showExactDrop = v),
                  ),
                ],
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
                        label: Text('${vehicleName(v)} for ${seatsOf(v)}'),
                      ),
                  ],
                  selected: {_vehicle},
                  onSelectionChanged: (s) => setState(() => _vehicle = s.first),
                ),
              ),
            ),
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
              label: 'Who can join',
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
            Field(
              label: 'Quoted fare',
              hint:
                  'What Uber, Ola, Rapido or an auto asks for the whole ride. '
                  'It is split equally, and you can change it later.',
              child: TextField(
                controller: _fare,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Fare',
                  prefixText: '₹ ',
                ),
              ),
            ),
            ActionButton(label: 'Create party', onPressed: _post),
          ],
        ),
      ),
    );
  }
}
