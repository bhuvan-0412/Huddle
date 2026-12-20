import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../core/material.dart';
import '../core/theme.dart';
import '../providers/places.dart';
import 'common.dart';

/// The blue dot on every map. Follows the phone while the map is open, if its
/// owner already allowed it. Otherwise [ShowMeButton] asks.
class MeLayer extends ConsumerStatefulWidget {
  const MeLayer({super.key});

  @override
  ConsumerState<MeLayer> createState() => _MeLayerState();
}

class _MeLayerState extends ConsumerState<MeLayer> {
  Timer? _again;

  @override
  void initState() {
    super.initState();
    void look() => unawaited(ref.read(myLocationProvider.notifier).look());
    look();
    _again = Timer.periodic(const Duration(seconds: 15), (_) => look());
  }

  @override
  void dispose() {
    _again?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(myLocationProvider);
    return MarkerLayer(
      markers: [
        if (me != null)
          Marker(
            point: LatLng(me.lat, me.lng),
            width: 24,
            height: 24,
            child: Semantics(
              label: 'You are here',
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1D4ED8),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Moves the map to where the phone is, asking for its location first if
/// needed.
class ShowMeButton extends ConsumerWidget {
  const ShowMeButton({super.key, required this.onFound});

  final ValueChanged<Point> onFound;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> show() async {
      try {
        onFound(
          ref.read(myLocationProvider) ??
              await ref.read(myLocationProvider.notifier).ask(),
        );
      } on NoLocation catch (error) {
        if (context.mounted) showMessage(context, error.message);
      }
    }

    return SizedBox.square(
      dimension: 48,
      child: Material(
        color: Colors.white,
        elevation: 2,
        shape: const CircleBorder(side: BorderSide(color: HuddleColors.edge)),
        child: IconButton(
          tooltip: 'Show where I am',
          icon: const Icon(Icons.my_location, color: HuddleColors.ink),
          onPressed: show,
        ),
      ),
    );
  }
}
