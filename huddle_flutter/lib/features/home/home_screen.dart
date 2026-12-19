import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:latlong2/latlong.dart';

import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/board.dart';
import '../../providers/places.dart';
import '../../widgets/board_row.dart';
import '../../widgets/common.dart';
import '../../widgets/pickup_sheet.dart';
import '../../widgets/rings.dart';
import '../find/matches.dart';
import '../find/pin_map_screen.dart';
import '../group/group_screen.dart';
import '../profile/profile_hub_screen.dart';
import '../start/start_screen.dart';
import 'big_board_screen.dart';
import 'radius.dart';
import 'route_map.dart';

/// The map, where this person is leaving from and going to, and the parties
/// that fit. Someone who scanned a group's code answers two questions first.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// The distance on the slider/box. Null until moved, so the suggestion shows.
  int? _radius;

  /// The distance searched for, set when the slider is released or box confirmed.
  int? _searched;
  final _radiusController = TextEditingController();
  final _radiusFocus = FocusNode();
  bool _radiusEdited = false;
  String? _radiusError;
  int _eta = 0;

  @override
  void dispose() {
    _radiusController.dispose();
    _radiusFocus.dispose();
    super.dispose();
  }

  void _syncRadiusBox(int radius) {
    final text = '$radius';
    if (_radiusController.text != text && !_radiusFocus.hasFocus) {
      _radiusController.text = text;
    }
  }

  void _applyTypedRadius(int fallback) {
    if (!_radiusEdited) return;
    _radiusEdited = false;
    final parsed = RadiusScale.parseTyped(_radiusController.text);
    if (parsed == null) {
      setState(() {
        _radiusError = 'Choose 100 to 5000 m';
        _radiusController.text = '$fallback';
      });
      return;
    }
    setState(() {
      _radiusError = null;
      _radius = parsed;
      _searched = parsed;
      _radiusController.text = '$parsed';
    });
  }

  String _coverageLine(
    Spot to,
    int radiusM,
    List<Area> areas,
    List<PartyView> parties,
  ) {
    const dist = Distance();
    final center = LatLng(to.lat, to.lng);
    final insideAreas = areas
        .where(
          (a) =>
              dist.as(LengthUnit.Meter, center, LatLng(a.lat, a.lng)) <=
              radiusM,
        )
        .map((a) => a.name)
        .toList();
    final dropping = parties
        .where(
          (p) =>
              p.dropLat != null &&
              p.dropLng != null &&
              dist.as(
                    LengthUnit.Meter,
                    center,
                    LatLng(p.dropLat!, p.dropLng!),
                  ) <=
                  radiusM,
        )
        .length;
    final areaText = switch (insideAreas.length) {
      0 => 'No landmarks inside ${metres(radiusM)}',
      1 => 'Covers ${insideAreas[0]}',
      2 => 'Covers ${insideAreas[0]} and ${insideAreas[1]}',
      _ =>
        'Covers ${insideAreas[0]}, ${insideAreas[1]} and '
            '${insideAreas.length - 2} more',
    };
    final partyText = switch (dropping) {
      0 => 'No parties show an exact drop here.',
      1 => '1 party shows its drop here.',
      _ => '$dropping parties show their drop here.',
    };
    return '$areaText. $partyText';
  }

  /// The group whose questions this person has answered.
  int? _entered;
  final _results = GlobalKey();

  /// Opens the group and brings its parties into view once they load.
  Future<void> _enter(Search search) async {
    setState(() => _entered = search.placeId);
    try {
      await ref.read(matchesProvider(search).future);
    } catch (_) {
      // The list shows its own error.
    }
    // The first pass can land before the rings are laid out, so aim twice.
    for (var pass = 0; pass < 2; pass++) {
      await WidgetsBinding.instance.endOfFrame;
      final results = _results.currentContext;
      if (results == null || !results.mounted) return;
      await Scrollable.ensureVisible(
        results,
        duration: MediaQuery.disableAnimationsOf(results)
            ? Duration.zero
            : const Duration(milliseconds: 250),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _radiusFocus.addListener(() {
      if (!_radiusFocus.hasFocus) {
        final suggested = ref.read(suggestedRadiusProvider).value ?? 1000;
        _applyTypedRadius(_radius ?? suggested);
      }
    });
    // Only if they already said yes to sharing it. Otherwise they tap first.
    ref.read(myLocationProvider.notifier).refreshIfAllowed();
  }

  Future<void> _changeDestination() async {
    final pin = await _pin(
      'Only used to measure distances. Nobody sees it.',
      ref.read(destinationProvider),
    );
    if (pin != null) ref.read(destinationProvider.notifier).go(pin);
  }

  Future<void> _changePickup() => showPickupSheet(
    context,
    ref,
    onUseMyLocation: _useMyLocation,
  );

  /// Shows where this person is and leaves from there. Someone in a group
  /// stays in it, unless they chose to leave.
  Future<void> _useMyLocation({bool leaveGroup = false}) async {
    try {
      final here = await ref.read(myLocationProvider.notifier).ask();
      final inGroup = ref.read(pickupProvider).value?.group ?? false;
      if (inGroup && !leaveGroup) return;
      await ref.read(pickupIdProvider.notifier).at(here.lat, here.lng);
    } on NoLocation catch (error) {
      if (mounted) showMessage(context, error.message);
    } catch (error) {
      if (mounted) showMessage(context, messageOf(error));
    }
  }

  Future<Spot?> _pin(String note, Spot? start) =>
      Navigator.of(context).push<Spot>(
        MaterialPageRoute(
          builder: (_) => PinMapScreen(note: note, start: start),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pickup = ref.watch(pickupProvider);
    final place = pickup.value;
    final to = ref.watch(destinationProvider);
    final suggested = ref.watch(suggestedRadiusProvider).value ?? 1000;
    final radius = _radius ?? suggested;
    if (place == null) {
      return Scaffold(
        body: SafeArea(
          child: pickup.hasError
              ? StateMessage.error(pickup.error!, () {
                  ref.invalidate(placesProvider);
                  ref.invalidate(pickupProvider);
                })
              : const LoadingRows(),
        ),
      );
    }
    final asking = place.group && _entered != place.id;
    final search = to == null
        ? null
        : (
            placeId: place.id!,
            to: to,
            radiusM: _searched ?? suggested,
            etaMinutes: _eta,
          );
    final areas = ref.watch(areasProvider).value ?? const [];
    final boardParties =
        ref.watch(boardProvider(place.id!)).value?.parties ?? const [];
    _syncRadiusBox(radius);
    return Scaffold(
      appBar: AppBar(
        title: Text(place.group ? place.name : 'Huddle'),
        actions: [
          if (MediaQuery.sizeOf(context).width >= 900)
            IconButton(
              tooltip: 'Show this board on a big screen',
              icon: const Icon(Icons.tv),
              onPressed: () => push(context, const BigBoardScreen()),
            ),
          TextButton.icon(
            onPressed: () => push(
              context,
              place.group ? GroupScreen(group: place) : const NewGroupScreen(),
            ),
            icon: const Icon(Icons.qr_code_2),
            label: Text(place.group ? 'Code' : 'Group'),
          ),
          IconButton(
            tooltip: 'Your profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () => push(context, const ProfileHubScreen()),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: PhoneWidth(
        // Not lazy, so entering a group can scroll straight to its parties.
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RouteMap(
                pickup: place,
                to: to,
                radiusM: radius,
                me: ref.watch(myLocationProvider),
                parties: boardParties,
                landmarks: areas,
                height: to == null ? 280 : 340,
                onLocate: _useMyLocation,
              ),
              if (to != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Text(
                    _coverageLine(to, radius, areas, boardParties),
                    style: text.bodySmall!.copyWith(color: HuddleColors.muted),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (asking) ...[
                      Text(
                        "You're in. Where are you going?",
                        style: text.titleLarge,
                      ),
                      const SizedBox(height: 12),
                    ],
                    _End(
                      icon: Icons.directions_walk,
                      label: 'From',
                      value: place.name,
                      onTap: _changePickup,
                    ),
                    const SizedBox(height: 10),
                    _End(
                      icon: Icons.flag,
                      label: 'To',
                      value: to == null
                          ? null
                          : to.name ??
                                to.landmark?.name ??
                                'Your pin on the map',
                      onTap: _changeDestination,
                    ),
                    if (to != null) ...[
                      const SizedBox(height: 20),
                      Field(
                        label: 'Drop me within ${metres(radius)}',
                        hint: suggested < 1000
                            ? 'You cover the rest yourself. After 9 pm we suggest '
                                  '${metres(suggested)} or less.'
                            : 'You cover the rest yourself.',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Slider(
                                    value: RadiusScale.toSlider(radius),
                                    semanticFormatterCallback: (v) =>
                                        metres(RadiusScale.fromSlider(v)),
                                    onChanged: (v) {
                                      final next = RadiusScale.fromSlider(v);
                                      setState(() {
                                        _radius = next;
                                        _radiusError = null;
                                        _radiusEdited = false;
                                        _radiusController.text = '$next';
                                      });
                                    },
                                    onChangeEnd: (v) {
                                      final next = RadiusScale.fromSlider(v);
                                      setState(() => _searched = next);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 96,
                                  child: TextField(
                                    controller: _radiusController,
                                    focusNode: _radiusFocus,
                                    keyboardType: TextInputType.number,
                                    textInputAction: TextInputAction.done,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    onChanged: (_) {
                                      _radiusEdited = true;
                                      if (_radiusError != null) {
                                        setState(() => _radiusError = null);
                                      }
                                    },
                                    onSubmitted: (_) =>
                                        _applyTypedRadius(radius),
                                    decoration: const InputDecoration(
                                      labelText: 'Metres',
                                      suffixText: 'm',
                                      isDense: true,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_radiusError != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                _radiusError!,
                                style: text.bodySmall!.copyWith(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (!asking)
                        Field(
                          label: "I'll be at the pickup in",
                          child: MinutesPicker(
                            options: const [0, 5, 10, 15, 20, 30],
                            value: _eta,
                            onChanged: (m) => setState(() => _eta = m),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              if (!asking) ...[
                Padding(
                  key: _results,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Text(
                    to == null ? 'Nearby parties' : 'Parties going your way',
                    style: text.titleLarge,
                  ),
                ),
                if (search == null)
                  _Board(
                    placeId: place.id!,
                    placeName: place.name,
                    onPick: _changeDestination,
                  )
                else
                  Matches(search: search),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActions(
        children: [
          if (!asking)
            FilledButton.icon(
              onPressed: () => push(context, const StartScreen()),
              icon: const Icon(Icons.add),
              label: const Text('Create a party'),
            )
          else if (search == null)
            FilledButton(
              onPressed: _changeDestination,
              child: const Text('Choose where you are going'),
            )
          else
            FilledButton(
              onPressed: () => _enter(search),
              child: const Text('Enter'),
            ),
        ],
      ),
    );
  }
}

/// One end of the trip, tappable to change.
class _End extends StatelessWidget {
  const _End({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        side: BorderSide(color: HuddleColors.edge),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(icon),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: text.bodySmall),
                    Text(
                      value ?? 'Choose your destination',
                      style: text.titleMedium,
                    ),
                  ],
                ),
              ),
              Text('Change', style: text.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}

/// Everything leaving from here, before a destination is chosen.
class _Board extends ConsumerWidget {
  const _Board({
    required this.placeId,
    required this.placeName,
    required this.onPick,
  });

  final int placeId;
  final String placeName;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(boardProvider(placeId))) {
        AsyncValue(value: final board?) when board.parties.isEmpty =>
          const StateMessage(
            title: 'No parties here yet',
            body: 'Create one and everyone near here sees it at once.',
          ),
        AsyncValue(value: final board?) => PartyRings(
          parties: board.parties,
          scale: () => timeScale(placeName, board.parties),
          hint: 'Nearer the middle leaves sooner',
          topLine: (p) => '${minutesUntil(p.leavesAt)} min',
          // The whole name is in the row below.
          bottomLine: (p) => p.dropLabel.split(' ').first,
          row: (party) => BoardRow(
            key: ValueKey(party.id),
            party: party,
            onTap: onPick,
          ),
        ),
        AsyncValue(:final error?) => StateMessage.error(
          error,
          () => ref.invalidate(boardProvider(placeId)),
        ),
        _ => const LoadingRows(),
      };
}
