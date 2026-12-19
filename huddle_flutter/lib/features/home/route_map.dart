import 'package:flutter_map/flutter_map.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/places.dart';

/// Where this person leaves from, where they are going, and how far from it
/// they accept being dropped.
class RouteMap extends StatelessWidget {
  const RouteMap({
    super.key,
    required this.pickup,
    required this.to,
    required this.radiusM,
    required this.me,
    required this.parties,
    this.onLocate,
    this.height = 280,
  });

  final Place pickup;
  final Spot? to;
  final int radiusM;
  final Point? me;
  final List<PartyView> parties;

  /// Offers to use this phone's location. Left out when there is no need.
  final VoidCallback? onLocate;
  final double height;

  @override
  Widget build(BuildContext context) {
    final from = LatLng(pickup.lat, pickup.lng);
    final end = to == null ? null : LatLng(to!.lat, to!.lng);
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          FlutterMap(
            // A new trip frames the map afresh.
            key: ValueKey((pickup.id, to?.lat, to?.lng)),
            options: MapOptions(
              initialCenter: from,
              initialZoom: 15,
              initialCameraFit: end == null
                  ? null
                  : CameraFit.coordinates(
                      coordinates: [from, end],
                      padding: const EdgeInsets.fromLTRB(56, 64, 56, 48),
                      maxZoom: 15,
                    ),
              minZoom: 10,
              maxZoom: 18,
              // Scrolling the page with a mouse must not zoom the map.
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.drag | InteractiveFlag.pinchZoom,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'space.serverpod.huddle',
              ),
              if (end != null) ...[
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: end,
                      radius: radiusM.toDouble(),
                      useRadiusInMeter: true,
                      color: HuddleColors.lilac.withValues(alpha: 0.55),
                      borderColor: HuddleColors.ink,
                      borderStrokeWidth: 2,
                    ),
                  ],
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [from, end],
                      color: HuddleColors.ink,
                      strokeWidth: 4,
                      pattern: StrokePattern.dashed(segments: const [12, 8]),
                    ),
                  ],
                ),
              ],
              MarkerLayer(
                markers: [
                  // Only parties whose leader shows the exact drop.
                  for (final p in parties)
                    if (p.dropLat != null && p.dropLng != null)
                      Marker(
                        point: LatLng(p.dropLat!, p.dropLng!),
                        width: 28,
                        height: 28,
                        child: Tooltip(
                          message: 'A party drops at ${p.dropLabel}',
                          child: const _Dot(Icons.group, 14),
                        ),
                      ),
                  if (me != null)
                    Marker(
                      point: LatLng(me!.lat, me!.lng),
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
                  Marker(
                    point: from,
                    width: 44,
                    height: 44,
                    child: const _Dot(Icons.directions_walk, 24),
                  ),
                  if (end != null)
                    Marker(
                      point: end,
                      width: 44,
                      height: 44,
                      child: const _Dot(Icons.flag, 24),
                    ),
                ],
              ),
              SimpleAttributionLayer.singleLink(
                text: '© OpenStreetMap contributors',
                onTap: () => launchUrl(
                  Uri.parse('https://www.openstreetmap.org/copyright'),
                ),
              ),
            ],
          ),
          if (me == null && onLocate != null)
            Positioned(
              top: 12,
              left: 20,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: onLocate,
                icon: const Icon(Icons.my_location, size: 20),
                label: const Text('Use my location'),
              ),
            ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.icon, this.size);

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: HuddleColors.ink,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
    ),
    child: Center(
      child: Icon(icon, color: Colors.white, size: size),
    ),
  );
}
