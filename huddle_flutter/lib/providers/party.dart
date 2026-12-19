import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../client.dart';
import 'live.dart';
import 'rider.dart';
import 'session.dart';

/// A one-off message for the person, shown as a snack bar.
final noticeProvider = NotifierProvider<Notice, ({int id, String text})?>(
  Notice.new,
);

class Notice extends Notifier<({int id, String text})?> {
  @override
  ({int id, String text})? build() => null;

  void show(String text) => state = (id: (state?.id ?? 0) + 1, text: text);
}

/// Who is looking for this person right now. Makes the screen flash.
final lookedForProvider = NotifierProvider<LookedFor, String?>(LookedFor.new);

class LookedFor extends Notifier<String?> {
  @override
  String? build() => null;

  void by(String? name) => state = name;
}

/// Whether someone in a party is looking at the home screen instead. Any new
/// stage brings them back.
final awayProvider = NotifierProvider<Away, bool>(Away.new);

class Away extends Notifier<bool> {
  @override
  bool build() => false;

  void go(bool away) => state = away;
}

/// Parties whose full-screen Meet colour has already auto-opened once.
/// Keeps refresh, reconnect, or pressing Back from opening it a second time.
final openedSpotProvider = NotifierProvider<OpenedSpot, Set<int>>(
  OpenedSpot.new,
);

class OpenedSpot extends Notifier<Set<int>> {
  @override
  Set<int> build() => const {};

  bool markOpened(int partyId) {
    if (state.contains(partyId)) return false;
    state = {...state, partyId};
    return true;
  }
}

/// The party this person is in, kept up to date by its live channel.
final partyProvider = AsyncNotifierProvider<PartyNotifier, PartyDetail?>(
  PartyNotifier.new,
);

class PartyNotifier extends AsyncNotifier<PartyDetail?> {
  StreamSubscription<PartyEvent>? _events;
  int? _partyId;
  int _reload = 0;

  @override
  Future<PartyDetail?> build() async {
    ref.onDispose(_stopListening);
    if (!ref.watch(signedInProvider)) return null;
    // Asked for beside the profile, not after it, to open the app sooner.
    final current = client.party.current()..ignore();
    // Nobody can be in a party before they finish signing up.
    if (!await ref.watch(profileProvider.selectAsync((p) => p.complete))) {
      return null;
    }
    final party = await current;
    if (ref.mounted) _listenTo(party?.party.id);
    return party;
  }

  void _stopListening() {
    _events?.cancel();
    _events = null;
    _partyId = null;
  }

  void _listenTo(int? partyId) {
    if (partyId == _partyId) return;
    _stopListening();
    _partyId = partyId;
    if (partyId == null) return;
    _events = keepAlive(
      () => client.live.party(partyId),
    ).listen(_onEvent, onError: (_) => _closed(null));
  }

  /// Shows a party the person just started, joined or changed.
  void open(PartyDetail party) {
    _reload++;
    ref.read(riderProvider.notifier).set(null);
    state = AsyncData(party);
    _listenTo(party.party.id);
  }

  /// Goes back to the board.
  void _closed(String? why) {
    _reload++;
    _stopListening();
    state = const AsyncData(null);
    ref.read(lookedForProvider.notifier).by(null);
    if (why != null) ref.read(noticeProvider.notifier).show(why);
  }

  void _onEvent(PartyEvent event) {
    final me = state.value?.me;
    final aboutMe = event.memberId != null && event.memberId == me?.id;
    switch (event.type) {
      case PartyEventType.find:
        if (aboutMe) {
          ref.read(lookedForProvider.notifier).by(event.message ?? 'Someone');
        }
      case PartyEventType.chat:
        ref.invalidate(chatProvider(event.partyId));
      case PartyEventType.declined when aboutMe:
        _closed(
          event.message ??
              "The leader couldn't take you this time. Try another party.",
        );
      case PartyEventType.noShow when aboutMe:
        _closed("The party left without you because you hadn't checked in.");
      case PartyEventType.cancelled:
        _closed(
          aboutMe ? null : (event.message ?? 'This party was cancelled.'),
        );
      case PartyEventType.left when aboutMe:
        _closed(null);
      case PartyEventType.go when me?.status == MemberStatus.requested:
        // After a solo go their request may still be alive, so refresh and
        // close only if they really were declined.
        unawaited(refresh());
      case PartyEventType.riding when me?.status == MemberStatus.requested:
        _closed('The party left before the leader answered you.');
      case PartyEventType.fare when event.memberId != null:
        if (aboutMe && event.message != null) {
          ref.read(noticeProvider.notifier).show(event.message!);
        }
        unawaited(refresh());
      case PartyEventType.fare when !(me?.isLeader ?? true):
        ref
            .read(noticeProvider.notifier)
            .show('The quoted fare is now ₹${event.message}.');
        unawaited(refresh());
      case PartyEventType.rideFound:
        unawaited(_refreshForRideFound());
      case PartyEventType.leaderChanged when aboutMe:
        ref
            .read(noticeProvider.notifier)
            .show("The leader left. You're leading the party now.");
        unawaited(refresh());
      default:
        unawaited(refresh());
    }
  }

  Future<void> _refreshForRideFound() async {
    final before = state.value?.ridePlate;
    await refresh();
    final after = state.value;
    if (!ref.mounted ||
        after == null ||
        after.me.status == MemberStatus.requested) {
      return;
    }
    final plate = after.ridePlate;
    if (plate != null && plate != before) {
      ref.read(noticeProvider.notifier).show('Ride found. Look for $plate.');
    }
  }

  Future<void> refresh() async {
    final id = _partyId;
    if (id == null) return;
    final mine = ++_reload;
    try {
      final next = await client.party.get(id);
      if (ref.mounted && mine == _reload) state = AsyncData(next);
    } on HuddleException {
      if (ref.mounted && mine == _reload) _closed(null);
    } catch (_) {
      // Offline. The live channel reloads when it reconnects.
    }
  }

  Future<void> leave() async {
    await client.party.leave(state.value!.party.id);
    _closed(null);
  }

  Future<void> dismiss() async {
    await client.party.dismiss(state.value!.party.id);
    _closed(null);
  }
}

final chatProvider = FutureProvider.autoDispose.family<List<ChatLine>, int>(
  (ref, partyId) => client.chat.list(partyId),
);

final quickRepliesProvider = FutureProvider<List<String>>((ref) {
  ref.watch(profileProvider);
  return client.chat.quickReplies();
});

final summaryProvider = FutureProvider.autoDispose.family<RideSummary, int>(
  (ref, partyId) => client.ride.summary(partyId),
);
