import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:huddle_client/huddle_client.dart';

import '../client.dart';

final areasProvider = FutureProvider<List<Area>>((ref) => client.party.areas());

/// How far from the drop Huddle suggests travelling right now. Shorter at night.
final suggestedRadiusProvider = FutureProvider.autoDispose<int>(
  (ref) => client.party.suggestedRadius(),
);

/// The group code this app was opened with (`?group=CODE`), until it has been
/// used or the person goes somewhere else.
final startCodeProvider = NotifierProvider<StartCode, String?>(StartCode.new);

class StartCode extends Notifier<String?> {
  @override
  String? build() {
    final code = Uri.base.queryParameters['group']?.trim() ?? '';
    return code.isEmpty ? null : code;
  }

  void used() => state = null;
}

/// The pickup point this phone is looking at: from a scanned code (`?at=1` or
/// `?group=CODE`), or this person's location or pin. Null until one of those.
final pickupIdProvider = NotifierProvider<PickupId, int?>(PickupId.new);

class PickupId extends Notifier<int?> {
  @override
  int? build() => int.tryParse(Uri.base.queryParameters['at'] ?? '');

  void choose(int id) {
    state = id;
    ref.read(startCodeProvider.notifier).used();
  }

  /// Back to no pickup, such as when leaving a group.
  void reset() {
    state = null;
    ref.read(startCodeProvider.notifier).used();
  }

  /// Leaves from any point on the map.
  Future<void> at(double lat, double lng) async =>
      choose((await client.party.pickupAt(lat, lng)).id!);
}

final pickupProvider = FutureProvider<Place?>((ref) async {
  final id = ref.watch(pickupIdProvider);
  if (id != null) return client.party.place(id);
  final code = ref.watch(startCodeProvider);
  if (code != null) {
    final group = await client.party.placeByCode(code);
    ref.read(pickupIdProvider.notifier).choose(group.id!);
    return group;
  }
  return null;
});

/// Where this person is going. Kept on the phone until they search or join.
final destinationProvider = NotifierProvider<Destination, Spot?>(
  Destination.new,
);

class Destination extends Notifier<Spot?> {
  @override
  Spot? build() => null;

  void go(Spot to) => state = to;

  void clear() => state = null;
}

/// Why the phone's location isn't available, in words for the person.
class NoLocation implements Exception {
  const NoLocation(this.message);

  final String message;
}

typedef Point = ({double lat, double lng});

/// Where the phone is, once its owner allows it. Kept up to date only while a
/// map is open, and never sent along with it.
final myLocationProvider = NotifierProvider<MyLocation, Point?>(MyLocation.new);

class MyLocation extends Notifier<Point?> {
  @override
  Point? build() => null;

  Future<Point> ask() async {
    try {
      var allowed = await Geolocator.checkPermission();
      if (allowed == LocationPermission.denied) {
        allowed = await Geolocator.requestPermission();
      }
      if (allowed == LocationPermission.denied ||
          allowed == LocationPermission.deniedForever) {
        throw const NoLocation(
          'Location is off. Choose your pickup on the map.',
        );
      }
      final here = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 12),
        ),
      );
      return state = (lat: here.latitude, lng: here.longitude);
    } on NoLocation {
      rethrow;
    } catch (_) {
      throw const NoLocation(
        "Couldn't find you. Choose your pickup on the map.",
      );
    }
  }

  /// Updates where the phone is for a map, for someone who allowed it before.
  Future<void> look() async {
    try {
      final allowed = await Geolocator.checkPermission();
      if (allowed != LocationPermission.always &&
          allowed != LocationPermission.whileInUse) {
        return;
      }
      final here = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (ref.mounted) state = (lat: here.latitude, lng: here.longitude);
    } catch (_) {
      // The last known point stays, or the button does.
    }
  }

  /// Starts from where the phone is, for someone who allowed it before.
  Future<void> refreshIfAllowed() async {
    try {
      final allowed = await Geolocator.checkPermission();
      if (allowed != LocationPermission.always &&
          allowed != LocationPermission.whileInUse) {
        return;
      }
      final here = await ask();
      // A scanned code or an earlier choice wins over where the phone is.
      if (ref.read(pickupIdProvider) == null &&
          ref.read(startCodeProvider) == null) {
        await ref.read(pickupIdProvider.notifier).at(here.lat, here.lng);
      }
    } catch (_) {
      // The button on the map is still there.
    }
  }
}

/// What a pickup point's code opens on another phone. Groups always use their
/// random code, never their numeric ID.
final joinLinkProvider = FutureProvider.family<String, int>((
  ref,
  placeId,
) async {
  final here = Uri.base;
  // Anywhere but this computer's own "localhost" already works for others.
  final app = here.scheme.startsWith('http') && here.host != 'localhost'
      ? here.origin
      : await client.party.appAddress();
  final place = await client.party.place(placeId);
  if (place.group && place.code != null) {
    return '$app/?group=${Uri.encodeQueryComponent(place.code!)}';
  }
  return '$app/?at=$placeId';
});

/// A named place a pin was moved from.
typedef Origin = ({String name, double lat, double lng, Area? landmark});

/// A point someone picked: a landmark, a searched place, or a pin. [origin] is
/// the place it was measured from, so a moved pin can be moved again without
/// its "Near" name being taken for a place.
typedef Spot = ({
  Area? landmark,
  double lat,
  double lng,
  String? name,
  Origin? origin,
});
