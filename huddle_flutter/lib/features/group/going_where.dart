import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/groups.dart';
import '../../widgets/common.dart';

/// "5 waiting, 2 seats open"
String goingLine(AreaGoing row) => [
  if (row.waiting > 0) '${row.waiting} waiting',
  row.openSeats == 0
      ? 'no party yet'
      : '${row.openSeats} ${row.openSeats == 1 ? 'seat' : 'seats'} open',
].join(', ');

/// How many people in the group are heading to each area. Counts, never names.
class GoingWhere extends ConsumerWidget {
  const GoingWhere({
    super.key,
    required this.placeId,
    this.onPick,
    this.onNotGoing,
  });

  final int placeId;

  /// Shows an area's parties, or starts its first one. Null while this person
  /// is already in a party.
  final void Function(AreaGoing row)? onPick;
  final VoidCallback? onNotGoing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final rows = ref.watch(goingProvider(placeId)).value;
    if (rows == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Section(
        title: "Who's going where",
        children: [
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                "Choose where you're going. Others see the count, not your "
                'name.',
                style: text.bodyMedium,
              ),
            ),
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) const Divider(indent: 20),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: onPick == null ? null : () => onPick!(row),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 8, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            row.mine ? '${row.area.name} (you)' : row.area.name,
                            style: text.titleMedium,
                          ),
                          Text(
                            goingLine(row),
                            style: text.bodyMedium!.copyWith(
                              color: HuddleColors.muted,
                            ),
                          ),
                          if (onPick != null)
                            Text(
                              row.openSeats > 0
                                  ? 'See parties'
                                  : 'Start this party',
                              style: text.bodyMedium!.copyWith(
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (row.mine && onNotGoing != null)
                  IconButton(
                    tooltip: "I'm not going",
                    icon: const Icon(Icons.close),
                    onPressed: onNotGoing,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
