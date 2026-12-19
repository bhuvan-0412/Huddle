import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../providers/board.dart';
import '../../providers/party.dart';
import '../../providers/places.dart';
import '../../providers/rider.dart';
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
        riding: ref.watch(ridingProvider),
      );
    });

/// The parties that fit, or a way to create the first one. Women-only ones
/// have their own box.
class Matches extends ConsumerWidget {
  const Matches({super.key, required this.search});

  final Search search;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ref.watch(matchesProvider(search));
    final parties = matches.value?.where((p) => !p.womenOnly).toList();
    if (parties == null) {
      return matches.hasError
          ? StateMessage.error(
              matches.error!,
              () => ref.invalidate(matchesProvider(search)),
            )
          : const LoadingRows(count: 2);
    }
    if (parties.isEmpty) {
      return const StateMessage(
        title: 'No match yet',
        body: 'Try a bigger drop distance, or create one.',
      );
    }
    return PartyRings(
      parties: parties,
      scale: () => distanceScale(search.radiusM),
      hint: 'Middle drops closest',
      topLine: (p) => rupees(_share(p)),
      bottomLine: (p) => '${minutesUntil(p.leavesAt)} min',
      row: (party) =>
          MatchRow(key: ValueKey(party.id), party: party, search: search),
    );
  }
}

/// What each person pays once this rider is in.
int _share(PartyView party) =>
    (party.quotedFare / (party.seatsTaken + 1)).ceil();

/// One party that fits, with the button that joins it.
class MatchRow extends ConsumerWidget {
  const MatchRow({super.key, required this.party, required this.search});

  final PartyView party;
  final Search search;

  Future<void> _join(WidgetRef ref) async {
    final notifier = ref.read(partyProvider.notifier);
    notifier.open(
      await client.party.join(
        party.id,
        etaMinutes: search.etaMinutes,
        destLat: search.to.lat,
        destLng: search.to.lng,
        radiusM: search.radiusM,
        rider: ref.read(riderProvider),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asks =
        party.joinMode == JoinMode.approve ||
        (party.womenOnly && ref.watch(riderProvider) != null);
    return BoardRow(
      party: party,
      detail: [
        party.dropDistanceM == 0
            ? 'Right at your stop'
            : '${metres(party.dropDistanceM ?? 0)} from your stop',
        '${vehicleName(party.vehicle)}, ${rupees(_share(party))} each',
      ].join('\n'),
      // Seats show instead while this person is already in a party.
      trailing: ref.watch(partyProvider).value != null
          ? null
          : ActionButton(
              label: asks ? 'Ask' : 'Join',
              onPressed: () => _join(ref),
            ),
    );
  }
}
