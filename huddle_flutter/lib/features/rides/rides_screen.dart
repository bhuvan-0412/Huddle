import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/party.dart';
import '../../widgets/common.dart';

/// Finished rides, loaded again whenever a party opens or closes.
final pastRidesProvider = FutureProvider.autoDispose<List<PastRide>>((ref) {
  ref.watch(partyProvider.select((p) => p.value?.party.id));
  return client.ride.past();
});

/// The party this person is in, then every ride they finished.
class RidesScreen extends ConsumerWidget {
  const RidesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final party = ref.watch(partyProvider).value;
    return Scaffold(
      appBar: PhoneBar(title: const Text('Rides')),
      body: PhoneWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            if (party != null) ...[
              Text('Now', style: text.titleLarge),
              const SizedBox(height: 10),
              _Card(
                onTap: () => ref.read(awayProvider.notifier).go(false),
                title: party.party.dropLabel,
                lines: [
                  'From ${fromPlace(party.party.place.name)}',
                  party.party.womenOnly
                      ? '${stageOf(party)}, women only'
                      : stageOf(party),
                ],
                trailing: const Icon(Icons.chevron_right),
              ),
              const SizedBox(height: 20),
            ],
            Text('Past rides', style: text.titleLarge),
            const SizedBox(height: 10),
            ...switch (ref.watch(pastRidesProvider)) {
              AsyncValue(value: final rides?) when rides.isEmpty => [
                Text(
                  'Rides you share show up here.',
                  style: text.bodyMedium,
                ),
              ],
              AsyncValue(value: final rides?) => [
                for (final ride in rides)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _Card(
                      key: ValueKey(ride.partyId),
                      title: ride.to,
                      lines: [
                        'From ${fromPlace(ride.from)}',
                        '${dayAndTime(ride.endedAt)}, ${ride.people} '
                            '${ride.people == 1 ? 'rider' : 'riders'}',
                        if (ride.riderName case final name?) 'For $name',
                      ],
                      trailing: Text(
                        rupees(ride.share),
                        style: text.titleMedium,
                      ),
                    ),
                  ),
              ],
              AsyncValue(:final error?) => [
                StateMessage.error(
                  error,
                  () => ref.invalidate(pastRidesProvider),
                ),
              ],
              _ => [const LoadingRows(count: 2)],
            },
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    super.key,
    required this.title,
    required this.lines,
    required this.trailing,
    this.onTap,
  });

  final String title;
  final List<String> lines;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        side: BorderSide(color: HuddleColors.edge),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleMedium),
                    for (final line in lines) Text(line, style: text.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}
