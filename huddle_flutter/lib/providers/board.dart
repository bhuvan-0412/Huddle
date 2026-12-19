import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../client.dart';
import 'live.dart';
import 'rider.dart';

/// [watching] is how many people have this board open, once known.
typedef Board = ({List<PartyView> parties, int? watching});

/// One pickup point's live board.
final boardProvider = AsyncNotifierProvider.autoDispose
    .family<BoardNotifier, Board, int>(BoardNotifier.new);

/// Temporary 10-second banner shown on the big board when a non-women-only
/// party taps Go. Holds only the area and colour, never names or plates.
final goBannerProvider = NotifierProvider.autoDispose
    .family<GoBannerNotifier, String?, int>(GoBannerNotifier.new);

class GoBannerNotifier extends Notifier<String?> {
  GoBannerNotifier(this.placeId);

  final int placeId;
  Timer? _clear;

  @override
  String? build() {
    ref.onDispose(() => _clear?.cancel());
    return null;
  }

  void show(String message) {
    _clear?.cancel();
    state = message;
    _clear = Timer(const Duration(seconds: 10), () {
      if (ref.mounted) state = null;
    });
  }
}

/// Goes up whenever something changes at a place, so everything that depends on
/// it reloads at the same moment as the board instead of after it.
final boardTickProvider = NotifierProvider.autoDispose
    .family<BoardTick, int, int>(BoardTick.new);

class BoardTick extends Notifier<int> {
  BoardTick(this.placeId);

  final int placeId;

  @override
  int build() => 0;

  void bump() => state++;
}

class BoardNotifier extends AsyncNotifier<Board> {
  BoardNotifier(this.placeId);

  final int placeId;
  int _reload = 0;
  int? _watching;

  @override
  Future<Board> build() async {
    final riding = ref.watch(ridingProvider);
    void changed() {
      ref.read(boardTickProvider(placeId).notifier).bump();
      unawaited(refresh());
    }

    final events =
        keepAlive(
          () => client.live.place(placeId, riding: riding),
        ).listen((event) {
          if (event.type == PartyEventType.presence) {
            _watching = int.tryParse(event.message ?? '');
            final now = state.value;
            if (now != null) {
              state = AsyncData((parties: now.parties, watching: _watching));
            }
          } else {
            if (event.type == PartyEventType.go &&
                event.message != null &&
                event.message!.isNotEmpty) {
              ref.read(goBannerProvider(placeId).notifier).show(event.message!);
            }
            changed();
          }
        }, onError: (_) {});
    // Parties drop off the board when their leaving time passes.
    final sweep = Timer.periodic(const Duration(minutes: 1), (_) => changed());
    ref.onDispose(() {
      events.cancel();
      sweep.cancel();
    });
    return (
      parties: await client.party.board(placeId, riding: riding),
      watching: _watching,
    );
  }

  Future<void> refresh() async {
    final mine = ++_reload;
    final next = await AsyncValue.guard(
      () => client.party.board(placeId, riding: ref.read(ridingProvider)),
    );
    // Only the newest answer counts, and a failed reload keeps the last board.
    if (!ref.mounted || mine != _reload) return;
    if (next case AsyncData(:final value)) {
      state = AsyncData((parties: value, watching: _watching));
    } else if (!state.hasValue) {
      state = AsyncError(next.error!, next.stackTrace!);
    }
  }
}
