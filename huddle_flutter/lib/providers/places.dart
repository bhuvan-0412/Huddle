import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:huddle_client/huddle_client.dart';

import '../client.dart';

final placesProvider = FutureProvider<List<Place>>(
  (ref) => client.party.places(),
);
final areasProvider = FutureProvider<List<Area>>((ref) => client.party.areas());

/// How far from the drop Huddle suggests travelling right now. Shorter at night.
final suggestedRadiusProvider = FutureProvider.autoDispose<int>(
  (ref) => client.party.suggestedRadius(),
);

/// The pickup point this phone is looking at: from a scanned code (`?at=1`),
/// this person's location or pin, or the first in the list.
final pickupIdProvider = NotifierProvider<PickupId, int?>(PickupId.new);

class PickupId extends Notifier<int?> {
  @override
  int? build() => int.tryParse(Uri.base.queryParameters['at'] ?? '');

  void choose(int id) => state = id;

  /// Leaves from any point on the map.
  Future<void> at(double lat, double lng) async =>
      state = (await client.party.pickupAt(lat, lng)).id;
}

final pickupProvider = FutureProvider<Place>((ref) async {
  final id = ref.watch(pickupIdProvider);
  final all = await ref.watch(placesProvider.future);
  if (id == null) return all.first;
  for (final p in all) {
    if (p.id == id) return p;
  }
  return client.party.place(id);
});

/// Where this person is going. Kept on the phone until they search or join.
final destinationProvider = NotifierProvider<Destination, Spot?>(
  Destination.new,
);

class Destination extends Notifier<Spot?> {
  @override
  Spot? build() => null;

  void go(Spot to) => state = to;
}

/// Why the phone's location isn't available, in words for the person.
class NoLocation implements Exception {
  const NoLocation(this.message);

  final String message;
}

typedef Point = ({double lat, double lng});

/// Where the phone is, once its owner asks for it. Read once, never followed.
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
          'Location is off for Huddle. Choose your pickup on the map instead.',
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
        "Couldn't find your location. Choose your pickup on the map instead.",
      );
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
      if (ref.read(pickupIdProvider) == null) {
        await ref.read(pickupIdProvider.notifier).at(here.lat, here.lng);
      }
    } catch (_) {
      // The button on the map is still there.
    }
  }
}

/// What a pickup point's code opens on another phone.
final joinLinkProvider = FutureProvider.family<String, int>((
  ref,
  placeId,
) async {
  final here = Uri.base;
  // Anywhere but this computer's own "localhost" already works for others.
  final app = here.scheme.startsWith('http') && here.host != 'localhost'
      ? here.origin
      : await client.party.appAddress();
  return '$app/?at=$placeId';
});

/// A point someone picked: a landmark, a searched place, or a pin.
typedef Spot = ({Area? landmark, double lat, double lng, String? name});
