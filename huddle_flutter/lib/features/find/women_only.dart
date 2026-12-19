import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/board.dart';
import '../../providers/party.dart';
import '../../providers/rider.dart';
import '../../widgets/board_row.dart';
import '../../widgets/common.dart';
import '../start/start_screen.dart';
import 'matches.dart';

/// Women-only parties, in their own box above the others. Shows nothing at
/// all unless the person riding is a woman.
class WomenOnlySection extends ConsumerWidget {
  const WomenOnlySection({
    super.key,
    required this.placeId,
    required this.search,
    required this.onPick,
  });

  final int placeId;

  /// Null until a destination is chosen. Then only parties that fit show.
  final Search? search;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(womenOnlyProvider);
    if (!access.allowed && !access.paused) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final search = this.search;
    final parties = search == null
        ? ref.watch(boardProvider(placeId)).value?.parties
        : ref.watch(matchesProvider(search)).value;
    final women = parties?.where((p) => p.womenOnly).toList();
    final free = ref.watch(partyProvider).value == null;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: HuddleColors.panel,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: HuddleColors.edge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Women only', style: text.titleLarge),
                Text(
                  access.paused
                      ? 'Paused while we check a report.'
                      : women == null
                      ? 'Loading…'
                      : women.isEmpty
                      ? search == null
                            ? 'None right now.'
                            : 'None going your way yet.'
                      : 'Only women can ride.',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          if (access.allowed) ...[
            for (final party in women ?? [])
              search == null
                  ? BoardRow(
                      key: ValueKey(party.id),
                      party: party,
                      onTap: onPick,
                    )
                  : MatchRow(
                      key: ValueKey(party.id),
                      party: party,
                      search: search,
                    ),
            if (free)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: OutlinedButton.icon(
                  onPressed: () =>
                      push(context, const StartScreen(womenOnly: true)),
                  icon: const Icon(Icons.add),
                  label: const Text('Create women-only party'),
                ),
              )
            else
              const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
