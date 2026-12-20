import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:latlong2/latlong.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/board.dart';
import '../../providers/groups.dart';
import '../../providers/party.dart';
import '../../providers/places.dart';
import '../../widgets/board_row.dart';
import '../../widgets/common.dart';
import '../../widgets/logo.dart';
import '../../widgets/pickup_sheet.dart';
import '../../widgets/rider_sheet.dart';
import '../../widgets/rings.dart';
import '../find/matches.dart';
import '../find/pin_map_screen.dart';
import '../find/women_only.dart';
import '../group/going_where.dart';
import '../group/group_screen.dart';
import '../group/join_group_screen.dart';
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
      0 => '${metres(radiusM)} around your drop',
      1 => 'Covers ${insideAreas[0]}',
      2 => 'Covers ${insideAreas[0]} and ${insideAreas[1]}',
      _ =>
        'Covers ${insideAreas[0]}, ${insideAreas[1]} and '
            '${insideAreas.length - 2} more',
    };
    final partyText = switch (dropping) {
      0 => '',
      1 => '. 1 party drops here',
      _ => '. $dropping parties drop here',
    };
    return '$areaText$partyText.';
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

  /// Counts this person towards their area in a group, or stops counting them.
  Future<void> _countMe(Place? place, Spot? to) async {
    if (place == null || !place.group) return;
    try {
      to == null
          ? await client.group.notGoing(place.id!)
          : await client.group.setGoing(place.id!, to.lat, to.lng);
    } catch (_) {
      // Only a count. Finding a party works without it.
    }
  }

  /// Shows an area's parties, or starts its first one.
  void _pickArea(Place place, AreaGoing row) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final area = row.area;
    var to = ref.read(destinationProvider);
    // Their own exact stop in this area is better than the area's landmark.
    if (to == null || !row.mine) {
      to = (
        landmark: area,
        lat: area.lat,
        lng: area.lng,
        name: area.name,
        origin: null,
      );
      ref.read(destinationProvider.notifier).go(to);
    }
    if (row.openSeats == 0) {
      setState(() => _entered = place.id);
      push(context, const StartScreen());
      return;
    }
    unawaited(
      _enter((
        placeId: place.id!,
        to: to,
        radiusM: _searched ?? ref.read(suggestedRadiusProvider).value ?? 1000,
        etaMinutes: _eta,
      )),
    );
  }

  /// Tells someone waiting that the first seats to their area just opened.
  void _announceSeats(
    Place place,
    AsyncValue<List<AreaGoing>>? before,
    AsyncValue<List<AreaGoing>> now,
  ) {
    AreaGoing? mine(AsyncValue<List<AreaGoing>>? rows) =>
        rows?.value?.where((r) => r.mine).firstOrNull;
    final was = mine(before);
    final row = mine(now);
    if (was == null || row == null || was.area.id != row.area.id) return;
    if (was.openSeats > 0 || row.openSeats == 0) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('A party to ${row.area.name} just opened'),
          duration: const Duration(seconds: 10),
          // Otherwise one with a button stays until it is tapped.
          persist: false,
          action: SnackBarAction(
            label: 'See it',
            onPressed: () {
              if (!mounted) return;
              Navigator.of(context).popUntil((route) => route.isFirst);
              _pickArea(place, row);
            },
          ),
        ),
      );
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
      'Private. Used to find matches.',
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
  /// [orChoose] opens the other choices when the location can't be read.
  Future<void> _useMyLocation({
    bool leaveGroup = false,
    bool orChoose = false,
  }) async {
    try {
      final here = await ref.read(myLocationProvider.notifier).ask();
      final inGroup = ref.read(pickupProvider).value?.group ?? false;
      if (inGroup && !leaveGroup) return;
      await ref.read(pickupIdProvider.notifier).at(here.lat, here.lng);
    } on NoLocation catch (error) {
      if (!mounted) return;
      showMessage(context, error.message);
      if (orChoose) await _changePickup();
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
    final party = ref.watch(partyProvider).value;
    final group = place?.group ?? false;
    final ended =
        group &&
        hasEnded(ref.watch(groupPlaceProvider(place!.id!)).value ?? place);
    final asking = group && _entered != place!.id;
    ref.listen(destinationProvider, (_, to) => unawaited(_countMe(place, to)));
    ref.listen(pickupProvider, (before, now) {
      if (now.isLoading || before?.value?.id == now.value?.id) return;
      // Only a group's own banner goes. Party notices must stay.
      if (before?.value?.group ?? false) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
      }
      unawaited(_countMe(before?.value, null));
      final to = ref.read(destinationProvider);
      if (to != null) unawaited(_countMe(now.value, to));
    });
    if (group) {
      ref.listen(
        goingProvider(place!.id!),
        (before, now) => _announceSeats(place, before, now),
      );
    }
    final search = to == null || place == null
        ? null
        : (
            placeId: place.id!,
            to: to,
            radiusM: _searched ?? suggested,
            etaMinutes: _eta,
          );
    final areas = ref.watch(areasProvider).value ?? const [];
    final boardParties = place == null
        ? const <PartyView>[]
        : ref.watch(boardProvider(place.id!)).value?.parties ?? const [];
    _syncRadiusBox(radius);
    return Scaffold(
      appBar: PhoneBar(
        leading: group
            ? IconButton(
                tooltip: asking ? 'Leave this group' : 'Back',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => asking
                    ? ref.read(pickupIdProvider.notifier).reset()
                    : setState(() => _entered = null),
              )
            : null,
        title: group ? Text(place!.name) : const HuddleLogo(height: 36),
        actions: [
          if (place != null && MediaQuery.sizeOf(context).width >= 900)
            IconButton(
              tooltip: 'Show this board on a big screen',
              icon: const Icon(Icons.tv),
              onPressed: () => push(context, const BigBoardScreen()),
            ),
          TextButton.icon(
            onPressed: () => push(
              context,
              group ? GroupScreen(group: place!) : const JoinGroupScreen(),
            ),
            icon: const Icon(Icons.qr_code_2),
            label: Text(group ? 'Code' : 'Group'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: PhoneWidth(
        // Not lazy, so entering a group can scroll straight to its parties.
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Section(
                  title: asking ? "You're in. Where to?" : 'Where to?',
                  children: [
                    TripRow(
                      icon: Icons.trip_origin,
                      label: 'From',
                      value: place?.name ?? 'Use my location',
                      empty: place == null,
                      onTap: place == null
                          ? () => _useMyLocation(orChoose: true)
                          : _changePickup,
                      trailing: place != null
                          ? null
                          : TextButton(
                              onPressed: _changePickup,
                              child: const Text('Choose'),
                            ),
                    ),
                    const Divider(indent: 54),
                    TripRow(
                      icon: Icons.flag,
                      label: 'To',
                      value: to == null
                          ? 'Search or pin a place'
                          : to.name ??
                                to.landmark?.name ??
                                'Your pin on the map',
                      empty: to == null,
                      onTap: _changeDestination,
                      trailing: to == null
                          ? null
                          : IconButton(
                              tooltip: 'Clear',
                              icon: const Icon(Icons.close),
                              onPressed: ref
                                  .read(destinationProvider.notifier)
                                  .clear,
                            ),
                    ),
                    const Divider(indent: 54),
                    const RiderRow(),
                  ],
                ),
              ),
              if (group && !ended)
                GoingWhere(
                  placeId: place!.id!,
                  onPick: party == null ? (row) => _pickArea(place, row) : null,
                  onNotGoing: () {
                    unawaited(_countMe(place, null));
                    ref.read(destinationProvider.notifier).clear();
                  },
                ),
              if (place != null)
                RouteMap(
                  pickup: place,
                  to: to,
                  radiusM: radius,
                  parties: boardParties,
                  landmarks: areas,
                  height: to == null ? 200 : 300,
                  onLocate: _useMyLocation,
                ),
              if (to != null && place != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Text(
                    _coverageLine(to, radius, areas, boardParties),
                    style: text.bodySmall!.copyWith(color: HuddleColors.muted),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (to != null) ...[
                      const SizedBox(height: 20),
                      Field(
                        label: 'Drop me within ${metres(radius)}',
                        hint: suggested < 1000
                            ? 'At night, ${metres(suggested)} or less is best.'
                            : 'You cover the rest.',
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
              if (pickup.hasError && ref.watch(startCodeProvider) != null)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(messageOf(pickup.error!), style: text.titleMedium),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => push(context, const JoinGroupScreen()),
                        child: const Text('Try another code'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: ref.read(pickupIdProvider.notifier).reset,
                        child: const Text('Continue without a group'),
                      ),
                    ],
                  ),
                )
              else if (ended)
                StateMessage(
                  title: 'This group has ended',
                  body: 'Create a new group to leave together.',
                  action: 'Create a new group',
                  onAction: () => push(context, const NewGroupScreen()),
                )
              else if (pickup.hasError)
                StateMessage.error(
                  pickup.error!,
                  () => ref.invalidate(pickupProvider),
                )
              else if (place == null)
                pickup.isLoading
                    ? const LoadingRows()
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Set your pickup',
                              style: text.headlineMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Then see parties leaving near you.',
                              style: text.bodyMedium,
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: () => _useMyLocation(orChoose: true),
                              icon: const Icon(Icons.my_location),
                              label: const Text('Use my location'),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  push(context, const JoinGroupScreen()),
                              icon: const Icon(Icons.groups),
                              label: const Text('Join a group'),
                            ),
                            const SizedBox(height: 24),
                            const YourGroups(),
                          ],
                        ),
                      )
              else if (!asking) ...[
                SizedBox(key: _results, height: 16),
                if (ref.watch(boardProvider(place.id!)).value?.watching
                    case final int hereNow when hereNow > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        hereNow == 1
                            ? '1 person here now'
                            : '$hereNow people here now',
                        style: text.titleMedium,
                      ),
                    ),
                  ),
                WomenOnlySection(
                  placeId: place.id!,
                  search: search,
                  onPick: _changeDestination,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                  child: Text(
                    to == null ? 'Nearby parties' : 'Going your way',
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
          if (party != null)
            FilledButton.icon(
              onPressed: () => ref.read(awayProvider.notifier).go(false),
              icon: const Icon(Icons.groups),
              label: const Text('Return to your party'),
            )
          else if (ended)
            FilledButton(
              onPressed: ref.read(pickupIdProvider.notifier).reset,
              child: const Text('Leave this group'),
            )
          else if (!asking)
            FilledButton.icon(
              onPressed: () => push(context, const StartScreen()),
              icon: const Icon(Icons.add),
              label: const Text('Create a party'),
            )
          else if (search == null)
            FilledButton(
              onPressed: _changeDestination,
              child: const Text('Choose a destination'),
            )
          else
            FilledButton(
              onPressed: () => _enter(search),
              child: const Text('See parties'),
            ),
        ],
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
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(boardProvider(placeId));
    final parties = board.value?.parties.where((p) => !p.womenOnly).toList();
    if (parties == null) {
      return board.hasError
          ? StateMessage.error(
              board.error!,
              () => ref.invalidate(boardProvider(placeId)),
            )
          : const LoadingRows();
    }
    if (parties.isEmpty) {
      return const StateMessage(
        title: 'No parties yet',
        body:
            'No parties at this pickup yet. Friends must choose the same '
            'pickup, or scan one Group QR.',
      );
    }
    return PartyRings(
      parties: parties,
      scale: () => timeScale(placeName, parties),
      hint: 'Middle leaves soonest',
      topLine: (p) => '${minutesUntil(p.leavesAt)} min',
      // The whole name is in the row below.
      bottomLine: (p) => p.dropLabel.split(' ').first,
      row: (party) =>
          BoardRow(key: ValueKey(party.id), party: party, onTap: onPick),
    );
  }
}
