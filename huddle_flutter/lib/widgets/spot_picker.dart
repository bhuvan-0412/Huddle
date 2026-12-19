import '../core/material.dart';
import '../features/find/pin_map_screen.dart';
import '../providers/places.dart';
import 'landmark_picker.dart';

/// Picks a point: a landmark from the list, or a pin on the map. The list also
/// works when map tiles don't load.
class SpotPicker extends StatelessWidget {
  const SpotPicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.pinNote,
  });

  final Spot? value;
  final ValueChanged<Spot> onChanged;
  final String pinNote;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PickerTile(
        value: value == null
            ? null
            : value!.landmark?.name ?? 'Your pin on the map',
        onTap: () async {
          final area = await pickLandmark(context);
          if (area != null) {
            onChanged((landmark: area, lat: area.lat, lng: area.lng));
          }
        },
      ),
      TextButton.icon(
        onPressed: () async {
          final pin = await Navigator.of(context).push<Spot>(
            MaterialPageRoute(
              builder: (_) => PinMapScreen(note: pinNote, start: value),
            ),
          );
          if (pin != null) onChanged(pin);
        },
        icon: const Icon(Icons.map_outlined),
        label: const Text('Or drop a pin on the map'),
      ),
    ],
  );
}
