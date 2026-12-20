import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/places.dart';
import '../../widgets/common.dart';
import '../../widgets/me_on_map.dart';

/// Marks an exact point by searching or moving the map under a fixed pin.
class PinMapScreen extends ConsumerStatefulWidget {
  const PinMapScreen({
    super.key,
    required this.note,
    this.start,
    this.searchPlaces,
    this.landmarksOverride,
  });

  /// Who will know this point.
  final String note;
  final Spot? start;

  /// Optional override for widget tests.
  final Future<List<PlaceResult>> Function(String query)? searchPlaces;
  final List<Area>? landmarksOverride;

  @override
  ConsumerState<PinMapScreen> createState() => _PinMapScreenState();
}

class _PinMapScreenState extends ConsumerState<PinMapScreen> {
  static const _distance = Distance();

  final _map = MapController();
  final _search = TextEditingController();
  final _focus = FocusNode();

  late LatLng _pin = widget.start != null
      ? LatLng(widget.start!.lat, widget.start!.lng)
      : _pickupFallback();

  /// The named place the pin is measured from, if one was chosen.
  late Origin? _chosen = _originOf(widget.start);

  bool _panelOpen = false;
  bool _loadingRemote = false;
  String? _remoteError;
  List<PlaceResult> _remoteResults = const [];
  Timer? _debounce;
  int _seq = 0;

  static Origin? _originOf(Spot? spot) {
    if (spot == null) return null;
    if (spot.origin != null) return spot.origin;
    final name = spot.name ?? spot.landmark?.name;
    // A "Near" name describes a point. It isn't a place to measure from.
    if (name == null || name.startsWith('Near ')) return null;
    return (
      name: name,
      lat: spot.lat,
      lng: spot.lng,
      landmark: spot.landmark,
    );
  }

  LatLng _pickupFallback() {
    final pickup = ref.read(pickupProvider).value;
    if (pickup != null) return LatLng(pickup.lat, pickup.lng);
    return const LatLng(17.4448, 78.3915);
  }

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (_focus.hasFocus && !_panelOpen) {
        setState(() => _panelOpen = true);
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _focus.dispose();
    _map.dispose();
    super.dispose();
  }

  /// Resolves the pin's honest label and whether it is still on a landmark.
  ({String label, Area? landmark}) _resolveSpot(List<Area> areas) {
    final chosen = _chosen;
    if (chosen != null) {
      final name = chosen.name;
      final moved = _distance.as(
        LengthUnit.Meter,
        LatLng(chosen.lat, chosen.lng),
        _pin,
      );
      if (moved <= 100) {
        return (label: name, landmark: chosen.landmark);
      }
      // 100 m to 1 km: pick whichever is closer between chosen place & landmarks.
      String? bestName;
      var bestDist = double.infinity;
      if (moved <= 1000) {
        bestName = name;
        bestDist = moved;
      }
      for (final a in areas) {
        final d = _distance.as(LengthUnit.Meter, _pin, LatLng(a.lat, a.lng));
        if (d <= 1000 && d < bestDist) {
          bestDist = d;
          bestName = a.name;
        }
      }
      if (bestName != null) {
        return (label: 'Near $bestName', landmark: null);
      }
      return (label: 'Your pin on the map', landmark: null);
    }

    // No chosen place: check nearest known landmark.
    Area? nearest;
    var bestDist = double.infinity;
    for (final a in areas) {
      final d = _distance.as(LengthUnit.Meter, _pin, LatLng(a.lat, a.lng));
      if (d < bestDist) {
        bestDist = d;
        nearest = a;
      }
    }
    if (nearest != null && bestDist <= 100) {
      return (label: nearest.name, landmark: nearest);
    }
    if (nearest != null && bestDist <= 1000) {
      return (label: 'Near ${nearest.name}', landmark: null);
    }
    return (label: 'Your pin on the map', landmark: null);
  }

  void _onQueryChanged(String raw) {
    setState(() {
      _panelOpen = true;
      _remoteError = null;
    });
    _debounce?.cancel();
    final query = raw.trim();
    if (query.length < 3) {
      _seq++;
      setState(() {
        _loadingRemote = false;
        _remoteResults = const [];
      });
      return;
    }
    final mySeq = ++_seq;
    setState(() => _loadingRemote = true);
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final searchFn = widget.searchPlaces ?? client.search.places;
        final results = await searchFn(query);
        if (!mounted || mySeq != _seq) return;
        setState(() {
          _loadingRemote = false;
          _remoteResults = results;
          _remoteError = null;
        });
      } catch (_) {
        if (!mounted || mySeq != _seq) return;
        setState(() {
          _loadingRemote = false;
          _remoteResults = const [];
          _remoteError = "Search is down. Move the map instead.";
        });
      }
    });
  }

  void _pickResult({
    required String name,
    required double lat,
    required double lng,
    Area? area,
  }) {
    final target = LatLng(lat, lng);
    _focus.unfocus();
    setState(() {
      _pin = target;
      _chosen = (name: name, lat: lat, lng: lng, landmark: area);
      _panelOpen = false;
    });
    _map.move(target, 16.5);
  }

  Future<void> _goToMyLocation() async {
    try {
      final here = await ref.read(myLocationProvider.notifier).ask();
      final target = LatLng(here.lat, here.lng);
      if (!mounted) return;
      setState(() {
        _pin = target;
        _chosen = null;
        _panelOpen = false;
      });
      _map.move(target, 16.5);
    } on NoLocation catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  void _zoomBy(double delta) {
    final cam = _map.camera;
    final next = (cam.zoom + delta).clamp(11.0, 18.0);
    _map.move(cam.center, next);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final allAreas =
        widget.landmarksOverride ?? ref.watch(areasProvider).value ?? const [];
    final resolved = _resolveSpot(allAreas);
    final query = _search.text.trim().toLowerCase();
    final matchedAreas = query.isEmpty
        ? (([...allAreas]..sort((a, b) {
                final da = _distance.as(
                  LengthUnit.Meter,
                  _pin,
                  LatLng(a.lat, a.lng),
                );
                final db = _distance.as(
                  LengthUnit.Meter,
                  _pin,
                  LatLng(b.lat, b.lng),
                );
                return da.compareTo(db);
              }))
              .take(6)
              .toList())
        : allAreas
              .where(
                (a) => '${a.name} ${a.locality}'.toLowerCase().contains(query),
              )
              .take(8)
              .toList();
    final showRemote = query.length >= 3;
    final nothingFound =
        showRemote &&
        !_loadingRemote &&
        _remoteError == null &&
        matchedAreas.isEmpty &&
        _remoteResults.isEmpty;

    return Scaffold(
      appBar: PhoneBar(title: const Text('Choose a place')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _pin,
              initialZoom: widget.start == null ? 13 : 16,
              minZoom: 11,
              maxZoom: 18,
              onPositionChanged: (camera, _) {
                if (_pin != camera.center) {
                  setState(() => _pin = camera.center);
                }
              },
              onTap: (_, _) {
                if (_panelOpen || _focus.hasFocus) {
                  _focus.unfocus();
                  setState(() => _panelOpen = false);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'space.serverpod.huddle',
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
          const Center(child: _Pin()),
          Positioned(
            right: 12,
            bottom: 44,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MapButton(
                  tooltip: 'My location',
                  icon: Icons.my_location,
                  onPressed: _goToMyLocation,
                ),
                const SizedBox(height: 8),
                _MapButton(
                  tooltip: 'Zoom in',
                  icon: Icons.add,
                  onPressed: () => _zoomBy(1),
                ),
                const SizedBox(height: 8),
                _MapButton(
                  tooltip: 'Zoom out',
                  icon: Icons.remove,
                  onPressed: () => _zoomBy(-1),
                ),
              ],
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 536),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Material(
                      color: Colors.white,
                      elevation: 2,
                      borderRadius: BorderRadius.circular(16),
                      child: TextField(
                        controller: _search,
                        focusNode: _focus,
                        textInputAction: TextInputAction.search,
                        onChanged: _onQueryChanged,
                        decoration: InputDecoration(
                          hintText: 'Search places in Hyderabad',
                          prefixIcon: const Icon(Icons.search),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          suffixIcon: _search.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  icon: const Icon(Icons.close),
                                  onPressed: () {
                                    _search.clear();
                                    _onQueryChanged('');
                                  },
                                ),
                        ),
                      ),
                    ),
                    if (_panelOpen)
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 280),
                        child: Material(
                          color: Colors.white,
                          elevation: 3,
                          borderRadius: BorderRadius.circular(16),
                          child: ListView(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            shrinkWrap: true,
                            children: [
                              if (query.isEmpty && matchedAreas.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    8,
                                    16,
                                    4,
                                  ),
                                  child: Text(
                                    'Nearby landmarks',
                                    style: text.labelMedium!.copyWith(
                                      color: HuddleColors.muted,
                                    ),
                                  ),
                                ),
                              for (final a in matchedAreas)
                                ListTile(
                                  leading: const Icon(Icons.place_outlined),
                                  title: Text(a.name),
                                  subtitle: Text(
                                    '${a.locality} · '
                                    '${metres(_distance.as(LengthUnit.Meter, _pin, LatLng(a.lat, a.lng)).round())}',
                                  ),
                                  onTap: () => _pickResult(
                                    name: a.name,
                                    lat: a.lat,
                                    lng: a.lng,
                                    area: a,
                                  ),
                                ),
                              if (_loadingRemote)
                                const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: LinearProgressIndicator(),
                                ),
                              if (_remoteError != null)
                                Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Text(
                                    _remoteError!,
                                    style: text.bodySmall!.copyWith(
                                      color: HuddleColors.muted,
                                    ),
                                  ),
                                ),
                              for (final r in _remoteResults)
                                ListTile(
                                  leading: const Icon(
                                    Icons.location_on_outlined,
                                  ),
                                  title: Text(r.name),
                                  subtitle: r.area.isEmpty
                                      ? null
                                      : Text(r.area),
                                  onTap: () => _pickResult(
                                    name: r.name,
                                    lat: r.lat,
                                    lng: r.lng,
                                  ),
                                ),
                              if (nothingFound)
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Text(
                                    'No place by that name in Hyderabad. '
                                    'Try a nearby road or area.',
                                    style: text.bodyMedium!.copyWith(
                                      color: HuddleColors.muted,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  resolved.label,
                  style: text.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.note,
                  style: text.bodySmall!.copyWith(color: HuddleColors.muted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop<Spot>((
                      landmark: resolved.landmark,
                      lat: _pin.latitude,
                      lng: _pin.longitude,
                      name: resolved.label == 'Your pin on the map'
                          ? null
                          : resolved.label,
                      origin: _chosen,
                    ));
                  },
                  child: const Text('Use this spot'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 48,
    child: Material(
      color: Colors.white,
      elevation: 2,
      shape: const CircleBorder(
        side: BorderSide(color: HuddleColors.edge),
      ),
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: HuddleColors.ink),
        onPressed: onPressed,
      ),
    ),
  );
}

/// Shows party members the exact drop.
class DropMapScreen extends StatefulWidget {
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
  State<DropMapScreen> createState() => _DropMapScreenState();
}

class _DropMapScreenState extends State<DropMapScreen> {
  final _map = MapController();

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: PhoneBar(title: Text(widget.label)),
    floatingActionButton: Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: ShowMeButton(
        onFound: (p) => _map.move(LatLng(p.lat, p.lng), 16),
      ),
    ),
    body: FlutterMap(
      mapController: _map,
      options: MapOptions(
        initialCenter: LatLng(widget.lat, widget.lng),
        initialZoom: 16,
        minZoom: 11,
        maxZoom: 18,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'space.serverpod.huddle',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: LatLng(widget.lat, widget.lng),
              width: 48,
              height: 92,
              child: const _Pin(),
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
