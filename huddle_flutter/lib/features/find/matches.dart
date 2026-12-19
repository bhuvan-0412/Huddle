import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../providers/board.dart';
import '../../providers/party.dart';
import '../../providers/places.dart';
import '../../widgets/board_row.dart';
import '../../widgets/common.dart';
import '../../widgets/rings.dart';

/// What a joiner is looking for. Parties are suggested only once this exists.
typedef Search = ({int placeId, Spot to, int radiusM, int etaMinutes});

/// Matches for a search, refreshed whenever the live board changes.
final matchesProvider = FutureProvider.autoDispose
    .family<List<PartyView>, Search>((ref, search) {
      ref.watch(
        boardProvider(search.placeId).select((board) => board.value?.parties),
      );
      return client.party.search(
        placeId: search.placeId,
        destLat: search.to.lat,
        destLng: search.to.lng,
        radiusM: search.radiusM,
        etaMinutes: search.etaMinutes,
      );
    });

/// The parties that fit, or a way to create the first one.
class Matches extends ConsumerWidget {
  const Matches({super.key, required this.search});

  final Search search;

  Future<void> _join(WidgetRef ref, PartyView party) async {
    final notifier = ref.read(partyProvider.notifier);
    notifier.open(
      await client.party.join(
        party.id,
        etaMinutes: search.etaMinutes,
        destLat: search.to.lat,
        destLng: search.to.lng,
        radiusM: search.radiusM,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(matchesProvider(search))) {
        AsyncValue(value: final parties?) when parties.isEmpty =>
          const StateMessage(
            title: 'No party fits yet',
            body:
                'New ones appear here by themselves. You could allow more '
                'distance, or create your own.',
          ),
        AsyncValue(value: final parties?) => PartyRings(
          parties: parties,
          scale: () => distanceScale(search.radiusM),
          hint: 'Nearer the middle drops you closer',
          topLine: (p) => rupees(_share(p)),
          bottomLine: (p) => '${minutesUntil(p.leavesAt)} min',
          row: (party) => BoardRow(
            key: ValueKey(party.id),
            party: party,
            detail: _detail(party),
            trailing: ActionButton(
              label: party.joinMode == JoinMode.instant ? 'Join' : 'Ask',
              onPressed: () => _join(ref, party),
            ),
          ),
        ),
        AsyncValue(:final error?) => StateMessage.error(
          error,
          () => ref.invalidate(matchesProvider(search)),
        ),
        _ => const LoadingRows(count: 2),
      };

  /// What each person pays once this rider is in.
  int _share(PartyView party) =>
      (party.quotedFare / (party.seatsTaken + 1)).ceil();

  String _detail(PartyView party) {
    final place = search.to.name ?? search.to.landmark?.name ?? 'your pin';
    return [
      party.dropDistanceM == 0
          ? 'Right by $place'
          : 'About ${metres(party.dropDistanceM ?? 0)} from $place',
      '${vehicleName(party.vehicle)}, about ${rupees(_share(party))} each with '
          'you${party.womenOnly ? ', women only' : ''}',
    ].join('\n');
  }
}
