import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/places.dart';
import '../../widgets/me_on_map.dart';

enum _MapMode { dropArea, wholeRoute }

/// Where this person leaves from, where they are going, and how far from it
/// they accept being dropped.
class RouteMap extends ConsumerStatefulWidget {
  const RouteMap({
    super.key,
    required this.pickup,
    required this.to,
    required this.radiusM,
    required this.parties,
    this.landmarks = const [],
    this.onLocate,
    this.height = 280,
  });

  final Place pickup;
  final Spot? to;
  final int radiusM;
  final List<PartyView> parties;
  final List<Area> landmarks;

  /// Offers to use this phone's location. Left out when there is no need.
  final VoidCallback? onLocate;
  final double height;

  @override
  ConsumerState<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends ConsumerState<RouteMap>
    with SingleTickerProviderStateMixin {
  static const _distance = Distance();
  final _controller = MapController();
  late final _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );
  _MapMode _mode = _MapMode.dropArea;
  bool _ready = false;

  LatLngBounds _circleBounds(LatLng centre, int radiusM) {
    final north = _distance.offset(centre, radiusM, 0);
    final east = _distance.offset(centre, radiusM, 90);
    final south = _distance.offset(centre, radiusM, 180);
    final west = _distance.offset(centre, radiusM, 270);
    return LatLngBounds(
      LatLng(south.latitude, west.longitude),
      LatLng(north.latitude, east.longitude),
    );
  }

  /// Where the phone is, unless it is too far off to fit on the same map.
  LatLng? _nearMe() {
    final me = ref.read(myLocationProvider);
    if (me == null) return null;
    final here = LatLng(me.lat, me.lng);
    final from = LatLng(widget.pickup.lat, widget.pickup.lng);
    return _distance.as(LengthUnit.Meter, here, from) <= 20000 ? here : null;
  }

  CameraFit _around(List<LatLng> points) => CameraFit.coordinates(
    coordinates: points,
    padding: const EdgeInsets.fromLTRB(56, 64, 56, 48),
    maxZoom: 15,
  );

  void _fitCamera({bool animate = true}) {
    if (!_ready) return;
    final from = LatLng(widget.pickup.lat, widget.pickup.lng);
    final to = widget.to;
    final me = _nearMe();
    if (to == null) {
      if (me == null) {
        _controller.move(from, 15);
      } else {
        _controller.fitCamera(_around([from, me]));
      }
      return;
    }
    final end = LatLng(to.lat, to.lng);
    final fit = _mode == _MapMode.dropArea && widget.radiusM > 0
        ? CameraFit.bounds(
            bounds: _circleBounds(end, widget.radiusM),
            padding: const EdgeInsets.fromLTRB(36, 56, 36, 36),
            maxZoom: 17,
          )
        : _around([from, end, ?me]);
    final target = fit.fit(_controller.camera);
    if (!animate || MediaQuery.disableAnimationsOf(context)) {
      _anim.stop();
      _controller.move(target.center, target.zoom);
      return;
    }
    final startCenter = _controller.camera.center;
    final startZoom = _controller.camera.zoom;
    _anim.stop();
    final tween = CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic);
    void listener() {
      final t = tween.value;
      _controller.move(
        LatLng(
          startCenter.latitude +
              (target.center.latitude - startCenter.latitude) * t,
          startCenter.longitude +
              (target.center.longitude - startCenter.longitude) * t,
        ),
        startZoom + (target.zoom - startZoom) * t,
      );
    }

    _anim
      ..removeListener(listener)
      ..reset()
      ..addListener(listener)
      ..forward().whenComplete(() {
        _anim.removeListener(listener);
        tween.dispose();
      });
  }

  @override
  void didUpdateWidget(RouteMap old) {
    super.didUpdateWidget(old);
    final tripChanged =
        old.pickup.id != widget.pickup.id ||
        old.to?.lat != widget.to?.lat ||
        old.to?.lng != widget.to?.lng;
    final radiusChanged = old.radiusM != widget.radiusM;
    if (tripChanged && widget.to != null && old.to == null) {
      _mode = _MapMode.dropArea;
    }
    if (tripChanged) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _fitCamera(animate: true),
      );
    } else if (radiusChanged && _mode == _MapMode.dropArea) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _fitCamera(animate: false),
      );
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Selects landmarks inside the circle that don't overlap each other.
  List<Area> _visibleLandmarks(LatLng end) {
    if (widget.radiusM <= 0 || widget.landmarks.isEmpty) return const [];
    final inside = widget.landmarks
        .where(
          (a) =>
              _distance.as(LengthUnit.Meter, end, LatLng(a.lat, a.lng)) <=
              widget.radiusM,
        )
        .toList();
    final minGapM = math.max(120.0, widget.radiusM * 0.28);
    final kept = <Area>[];
    for (final a in inside) {
      final point = LatLng(a.lat, a.lng);
      final overlaps = kept.any(
        (k) =>
            _distance.as(LengthUnit.Meter, point, LatLng(k.lat, k.lng)) <
            minGapM,
      );
      if (!overlaps) kept.add(a);
      if (kept.length >= 6) break;
    }
    return kept;
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(myLocationProvider);
    // Once the phone is found, bring it into view with the rest.
    ref.listen(myLocationProvider, (before, now) {
      if (before != null || now == null) return;
      if (widget.to == null || _mode == _MapMode.wholeRoute) _fitCamera();
    });
    final from = LatLng(widget.pickup.lat, widget.pickup.lng);
    final end = widget.to == null
        ? null
        : LatLng(widget.to!.lat, widget.to!.lng);
    final edge = end != null && widget.radiusM > 0
        ? _distance.offset(end, widget.radiusM, 90)
        : null;
    final labelPoint = end != null && edge != null
        ? LatLng(end.latitude, (end.longitude + edge.longitude) / 2)
        : null;
    final insideLandmarks = end != null && widget.radiusM > 0
        ? _visibleLandmarks(end)
        : const <Area>[];
    final screenH = MediaQuery.sizeOf(context).height;
    final mapHeight = end != null && widget.radiusM > 0
        ? math.min(widget.height, math.max(220.0, screenH * 0.42))
        : widget.height;

    return SizedBox(
      height: mapHeight,
      child: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter: end ?? from,
              initialZoom: 15,
              initialCameraFit: end == null
                  ? (_nearMe() == null ? null : _around([from, _nearMe()!]))
                  : (_mode == _MapMode.dropArea && widget.radiusM > 0
                        ? CameraFit.bounds(
                            bounds: _circleBounds(end, widget.radiusM),
                            padding: const EdgeInsets.fromLTRB(36, 56, 36, 36),
                            maxZoom: 17,
                          )
                        : _around([from, end, ?_nearMe()])),
              minZoom: 10,
              maxZoom: 18,
              onMapReady: () {
                _ready = true;
              },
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
                if (widget.radiusM > 0)
                  CircleLayer(
                    circles: [
                      CircleMarker(
                        point: end,
                        radius: widget.radiusM.toDouble(),
                        useRadiusInMeter: true,
                        color: HuddleColors.lilac.withValues(alpha: 0.18),
                        borderColor: HuddleColors.ink,
                        borderStrokeWidth: 2.5,
                      ),
                    ],
                  ),
                PolylineLayer(
                  polylines: [
                    if (_mode == _MapMode.wholeRoute || widget.radiusM == 0)
                      Polyline(
                        points: [from, end],
                        color: HuddleColors.ink,
                        strokeWidth: 4,
                        pattern: StrokePattern.dashed(segments: const [12, 8]),
                      ),
                    if (edge != null)
                      Polyline(
                        points: [end, edge],
                        color: HuddleColors.ink,
                        strokeWidth: 2,
                      ),
                  ],
                ),
              ],
              MarkerLayer(
                markers: [
                  for (final a in insideLandmarks)
                    Marker(
                      point: LatLng(a.lat, a.lng),
                      width: 110,
                      height: 28,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: HuddleColors.edge,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            a.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: HuddleColors.ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (labelPoint != null)
                    Marker(
                      point: labelPoint,
                      width: 72,
                      height: 26,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: HuddleColors.ink,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            metres(widget.radiusM),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  // Only parties whose leader shows the exact drop.
                  for (final p in widget.parties)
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
              const MeLayer(),
              SimpleAttributionLayer.singleLink(
                text: '© OpenStreetMap contributors',
                onTap: () => launchUrl(
                  Uri.parse('https://www.openstreetmap.org/copyright'),
                ),
              ),
            ],
          ),
          // Not beside the button below, which asks for the same thing.
          if (me != null || widget.onLocate == null || end != null)
            Positioned(
              right: 12,
              bottom: 28,
              child: ShowMeButton(
                onFound: (p) => _controller.move(LatLng(p.lat, p.lng), 15),
              ),
            ),
          if (end != null && widget.radiusM > 0)
            Positioned(
              top: 10,
              left: 12,
              child: Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Drop area'),
                    selected: _mode == _MapMode.dropArea,
                    onSelected: (_) {
                      setState(() => _mode = _MapMode.dropArea);
                      _fitCamera();
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Whole route'),
                    selected: _mode == _MapMode.wholeRoute,
                    onSelected: (_) {
                      setState(() => _mode = _MapMode.wholeRoute);
                      _fitCamera();
                    },
                  ),
                ],
              ),
            )
          else if (me == null && widget.onLocate != null)
            Positioned(
              top: 12,
              left: 20,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: widget.onLocate,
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
