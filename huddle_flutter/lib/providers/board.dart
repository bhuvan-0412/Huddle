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

class BoardNotifier extends AsyncNotifier<Board> {
  BoardNotifier(this.placeId);

  final int placeId;
  int _reload = 0;
  int? _watching;

  @override
  Future<Board> build() async {
    final riding = ref.watch(ridingProvider);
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
            unawaited(refresh());
          }
        }, onError: (_) {});
    // Parties drop off the board when their leaving time passes.
    final sweep = Timer.periodic(const Duration(minutes: 1), (_) => refresh());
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
