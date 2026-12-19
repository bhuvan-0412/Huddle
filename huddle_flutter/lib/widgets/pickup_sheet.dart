import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/material.dart';
import '../core/theme.dart';
import '../features/find/pin_map_screen.dart';
import '../providers/places.dart';
import 'common.dart';

/// Shared pickup point chooser used by both HomeScreen and StartScreen so
/// changing the pickup from Create party never loses form state.
Future<void> showPickupSheet(
  BuildContext context,
  WidgetRef ref, {
  Future<void> Function({bool leaveGroup})? onUseMyLocation,
}) async {
  final now = ref.read(pickupProvider).value;
  final places = ref.read(placesProvider).value ?? [];
  final pickup = ref.read(pickupIdProvider.notifier);
  final action = await showModalBottomSheet<Future<void> Function()>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                now?.group ?? false
                    ? 'Leave this group and start from'
                    : 'Where are you leaving from?',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            _Choice(
              icon: Icons.my_location,
              label: 'Use my location',
              onTap: () => Navigator.of(context).pop(() async {
                if (onUseMyLocation != null) {
                  await onUseMyLocation(leaveGroup: true);
                } else {
                  final here = await ref
                      .read(myLocationProvider.notifier)
                      .ask();
                  await pickup.at(here.lat, here.lng);
                }
              }),
            ),
            _Choice(
              icon: Icons.map_outlined,
              label: 'Choose on the map',
              onTap: () async {
                final navigator = Navigator.of(context);
                final pin = await navigator.push<Spot>(
                  MaterialPageRoute(
                    builder: (_) => PinMapScreen(
                      note: 'Others see this pickup to about 100 m.',
                      start: now == null
                          ? null
                          : (
                              landmark: null,
                              lat: now.lat,
                              lng: now.lng,
                              name: now.name,
                            ),
                    ),
                  ),
                );
                if (pin != null) {
                  navigator.pop(() => pickup.at(pin.lat, pin.lng));
                }
              },
            ),
            for (final p in places)
              _Choice(
                icon: p.demo ? Icons.science_outlined : Icons.train_outlined,
                label: p.demo ? 'Demo mode' : p.name,
                onTap: () => Navigator.of(
                  context,
                ).pop(() async => pickup.choose(p.id!)),
              ),
          ],
        ),
      ),
    ),
  );
  if (action == null) return;
  try {
    await action();
  } catch (error) {
    if (context.mounted) showMessage(context, messageOf(error));
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
    minTileHeight: 56,
    leading: Icon(icon, color: HuddleColors.ink),
    title: Text(label, style: Theme.of(context).textTheme.titleMedium),
    onTap: onTap,
  );
}
