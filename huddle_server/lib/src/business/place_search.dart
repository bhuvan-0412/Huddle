import 'dart:convert';

import 'package:http/http.dart' as http;

import '../generated/protocol.dart';
import 'matching.dart';

/// Queries Photon (OpenStreetMap) for places inside the Hyderabad coverage area.
///
/// Called only from the server with the typed query and a generic User-Agent,
/// so the external search service never sees rider identities or addresses.
/// Never logs search queries.
class PlaceSearch {
  PlaceSearch({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _timeout = Duration(seconds: 5);
  static const _cacheTtl = Duration(hours: 24);
  static const _maxCacheEntries = 500;
  static const _rateLimitPerMin = 30;

  // Hyderabad reference centre (matches existing landmarks seed).
  static const _hyderabadLat = 17.44;
  static const _hyderabadLng = 78.44;

  static final _cache = <String, ({DateTime at, List<PlaceResult> items})>{};
  static final _requests = <int, List<DateTime>>{};

  /// Clears cache and rate limits (useful for tests).
  static void resetForTest() {
    _cache.clear();
    _requests.clear();
  }

  /// Normalises a query for length checks and cache keys.
  static String normaliseQuery(String query) =>
      query.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  /// Checks per-user rate limit (~30 requests/minute) and prunes stale users.
  static bool allowUser(int profileId, DateTime now) {
    final cutoff = now.subtract(const Duration(minutes: 1));
    _requests.removeWhere((_, times) {
      times.removeWhere((t) => t.isBefore(cutoff));
      return times.isEmpty;
    });
    final list = _requests.putIfAbsent(profileId, () => []);
    if (list.length >= _rateLimitPerMin) return false;
    list.add(now);
    return true;
  }

  /// Searches Photon for [rawQuery], filtering to results within [coverageM] of
  /// at least one known landmark in [areas].
  Future<List<PlaceResult>> search(
    String rawQuery,
    List<Area> areas, {
    DateTime? now,
  }) async {
    final query = normaliseQuery(rawQuery);
    if (query.length < 3 || query.length > 80) return [];

    final current = now ?? DateTime.now().toUtc();
    final cached = _cache[query];
    if (cached != null && current.difference(cached.at) < _cacheTtl) {
      return cached.items;
    }

    final uri = Uri.https('photon.komoot.io', '/api/', {
      'q': rawQuery.trim(),
      'lang': 'en',
      'limit': '8',
      'bbox': '78.10,17.15,78.75,17.70',
      'lat': '$_hyderabadLat',
      'lon': '$_hyderabadLng',
    });

    final response = await _client
        .get(uri, headers: {'User-Agent': 'Huddle/1.0'})
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException(
        'Place search answered ${response.statusCode}',
        uri,
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    final results = parsePhoton(decoded, areas);

    _cache.remove(query);
    _cache[query] = (at: current, items: results);
    while (_cache.length > _maxCacheEntries) {
      _cache.remove(_cache.keys.first);
    }
    return results;
  }

  /// Parses a Photon GeoJSON response into deduplicated [PlaceResult] items
  /// inside the Hyderabad coverage area.
  static List<PlaceResult> parsePhoton(dynamic decoded, List<Area> areas) {
    if (decoded is! Map<String, dynamic>) return [];
    final features = decoded['features'];
    if (features is! List) return [];

    final out = <PlaceResult>[];
    for (final raw in features) {
      if (raw is! Map) continue;
      final geometry = raw['geometry'];
      final props = raw['properties'];
      if (geometry is! Map || props is! Map) continue;
      final coords = geometry['coordinates'];
      if (coords is! List || coords.length < 2) continue;
      final lng = (coords[0] as num?)?.toDouble();
      final lat = (coords[1] as num?)?.toDouble();
      if (lat == null || lng == null) continue;

      final inCoverage =
          areas.isEmpty ||
          areas.any((a) => haversineM(lat, lng, a.lat, a.lng) <= coverageM);
      if (!inCoverage) continue;

      final name = _clean(
        props['name'] ?? props['street'] ?? props['district'],
      );
      if (name.isEmpty) continue;
      // Charminar the monument is a place to go. Charminar mandal is not.
      if (props['osm_key'] == 'boundary' || _isAdminArea(name)) continue;

      final district = _stripWard(
        _clean(props['district'] ?? props['suburb'] ?? props['neighbourhood']),
      );
      final city = _clean(props['city']);
      final state = _clean(props['state']);
      final areaParts = [
        if (district.isNotEmpty && district.toLowerCase() != name.toLowerCase())
          district,
        if (city.isNotEmpty && city.toLowerCase() != name.toLowerCase()) city,
      ];
      final area = areaParts.isNotEmpty
          ? areaParts.take(2).join(', ')
          : (state.toLowerCase() == name.toLowerCase() ? '' : state);

      final duplicate = out.any(
        (existing) =>
            existing.name.toLowerCase() == name.toLowerCase() &&
            haversineM(existing.lat, existing.lng, lat, lng) <
                // Two rows that read the same can't be told apart.
                (existing.area.split(',').first == area.split(',').first
                    ? 1500
                    : 80),
      );
      if (duplicate) continue;

      out.add(PlaceResult(name: name, area: area, lat: lat, lng: lng));
    }
    return out;
  }

  static bool _isAdminArea(String name) => RegExp(
    r'(^ward\s+\d+$|\b(mandal|tehsil|taluka?)$)',
    caseSensitive: false,
  ).hasMatch(name);

  static String _stripWard(String raw) => raw
      .replaceFirst(RegExp(r'^ward\s+\d+\s+', caseSensitive: false), '')
      .trim();

  static String _clean(Object? value) => value is String ? value.trim() : '';
}
