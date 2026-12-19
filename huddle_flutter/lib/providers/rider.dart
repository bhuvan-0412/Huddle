import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import 'session.dart';

/// Who the next seat is for, when it isn't the person holding the phone. Goes
/// back to null after every party, so nobody books for the wrong person.
final riderProvider = NotifierProvider<RiderNotifier, Rider?>(
  RiderNotifier.new,
);

class RiderNotifier extends Notifier<Rider?> {
  @override
  Rider? build() {
    ref.watch(signedInProvider);
    return null;
  }

  void set(Rider? rider) => state = rider;
}

/// The gender to search with, or null to use the person's own.
final ridingProvider = Provider<Gender?>(
  (ref) => ref.watch(riderProvider)?.gender,
);

/// Whether this account can use women-only parties right now.
/// Booking a seat for a woman does not grant access to a non-woman account.
final womenOnlyProvider = Provider<({bool allowed, bool paused})>((ref) {
  final me = ref.watch(profileProvider).value;
  final riding = ref.watch(ridingProvider);
  final woman =
      me?.gender == Gender.female &&
      (riding == null || riding == Gender.female);
  final paused = me?.womenOnlyPaused ?? false;
  return (allowed: woman && !paused, paused: woman && paused);
});
