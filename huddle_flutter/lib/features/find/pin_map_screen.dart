import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/places.dart';

/// Marks an exact point by moving the map under a fixed pin.
class PinMapScreen extends StatefulWidget {
  const PinMapScreen({super.key, required this.note, this.start});

  /// Who will know this point.
  final String note;
  final Spot? start;

  @override
  State<PinMapScreen> createState() => _PinMapScreenState();
}

class _PinMapScreenState extends State<PinMapScreen> {
  late LatLng _pin = widget.start == null
      ? const LatLng(17.4448, 78.3915)
      : LatLng(widget.start!.lat, widget.start!.lng);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Move the map under the pin')),
    body: _Map(
      center: _pin,
      zoom: widget.start == null ? 13 : 15,
      onMove: (center) => _pin = center,
      // The tip of the pin marks the centre of the map.
      overlay: const Center(child: _Pin()),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.note,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () => Navigator.of(context).pop<Spot>((
              landmark: null,
              lat: _pin.latitude,
              lng: _pin.longitude,
            )),
            child: const Text('Use this spot'),
          ),
        ],
      ),
    ),
  );
}

/// Shows party members the exact drop.
class DropMapScreen extends StatelessWidget {
  const DropMapScreen({
    super.key,
    required this.label,
    required this.lat,
    required this.lng,
  });

  final String label;
  final double lat;
  final double lng;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(label)),
    body: _Map(
      center: LatLng(lat, lng),
      zoom: 16,
      markers: [
        Marker(
          point: LatLng(lat, lng),
          width: 48,
          height: 92,
          child: const _Pin(),
        ),
      ],
    ),
  );
}

/// Padded so its tip, not its middle, sits on the point.
class _Pin extends StatelessWidget {
  const _Pin();

  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: Padding(
      padding: EdgeInsets.only(bottom: 44),
      child: Icon(Icons.location_on, size: 48, color: HuddleColors.red),
    ),
  );
}

class _Map extends StatelessWidget {
  const _Map({
    required this.center,
    required this.zoom,
    this.onMove,
    this.markers = const [],
    this.overlay,
  });

  final LatLng center;
  final double zoom;
  final ValueChanged<LatLng>? onMove;
  final List<Marker> markers;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      FlutterMap(
        options: MapOptions(
          initialCenter: center,
          initialZoom: zoom,
          minZoom: 11,
          maxZoom: 18,
          onPositionChanged: (camera, _) => onMove?.call(camera.center),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'space.serverpod.huddle',
          ),
          if (markers.isNotEmpty) MarkerLayer(markers: markers),
          SimpleAttributionLayer.singleLink(
            text: '© OpenStreetMap contributors',
            onTap: () => launchUrl(
              Uri.parse('https://www.openstreetmap.org/copyright'),
            ),
          ),
        ],
      ),
      ?overlay,
    ],
  );
}
