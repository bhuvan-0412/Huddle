import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:share_plus/share_plus.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/party.dart';
import '../../widgets/common.dart';
import '../../widgets/rings.dart';
import 'chat_screen.dart';
import 'member_row.dart';
import 'ride_view.dart';

/// Who owes what and the ride summary, shown on every phone at once.
class SummaryView extends ConsumerWidget {
  const SummaryView({super.key, required this.detail});

  final PartyDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final party = detail.party;
    final leader = detail.me.isLeader;
    final share = rupees(detail.share);
    final reached = detail.me.status == MemberStatus.reached;
    return Scaffold(
      body: SafeArea(
        child: PhoneWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              Text(
                leader
                    ? 'Everyone owes you $share'
                    : 'You owe $share to ${party.leaderName}',
                style: text.displaySmall,
              ),
              const SizedBox(height: 6),
              Text(
                '${rupees(party.quotedFare)} split ${detail.members.length} '
                'ways. Settle it however you like.',
                style: text.bodyLarge,
              ),
              const SizedBox(height: 20),
              switch (ref.watch(summaryProvider(party.id))) {
                AsyncValue(value: final ride?) => _Card(
                  ride: ride,
                  party: party,
                  go: goPalette[(detail.colorIndex ?? 0) % goPalette.length],
                ),
                AsyncValue(:final error?) => StateMessage.error(
                  error,
                  () => ref.invalidate(summaryProvider(party.id)),
                ),
                _ => const LoadingRows(),
              },
              const SizedBox(height: 20),
              if (!reached) ...[
                ReachedButton(detail: detail),
                const SizedBox(height: 20),
              ],
              Text(
                leader ? 'Did everyone pay you?' : 'You rode with',
                style: text.titleMedium,
              ),
              if (leader)
                Text(
                  'Marking someone unpaid shows on their track record. You can '
                  'undo it here.',
                  style: text.bodySmall,
                ),
              for (final m in detail.members)
                if (!m.isMe)
                  MemberRow(
                    key: ValueKey(m.id),
                    member: m,
                    status: leader
                        ? (m.unpaidHere ? 'Marked unpaid' : 'Counted as paid')
                        : m.status == MemberStatus.reached
                        ? 'Reached'
                        : 'Not confirmed yet',
                    actions: [
                      if (leader)
                        ActionButton(
                          label: m.unpaidHere ? 'They paid' : "Didn't pay",
                          outlined: true,
                          onPressed: () async => ref
                              .read(partyProvider.notifier)
                              .open(
                                await client.party.markUnpaid(
                                  m.id,
                                  !m.unpaidHere,
                                ),
                              ),
                        ),
                    ],
                  ),
              const SizedBox(height: 20),
              ActionButton(
                label: reached ? 'Done' : 'Close without confirming',
                outlined: !reached,
                onPressed: ref.read(partyProvider.notifier).dismiss,
              ),
              TextButton(
                onPressed: () => push(context, ChatScreen(party: party)),
                child: const Text('Read the chat'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.ride, required this.party, required this.go});

  final RideSummary ride;
  final PartyView party;
  final GoColor go;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(
      context,
    ).textTheme.apply(bodyColor: go.on, displayColor: go.on);
    final saved = 'You saved ${rupees(ride.savedEach)}';
    final minutes = ride.minutes ?? 0;
    final vehicle = switch (party.vehicle) {
      VehicleType.auto => 'auto',
      VehicleType.cab => 'cab',
      VehicleType.suv => 'SUV',
    };
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 700),
      curve: Curves.easeOutQuint,
      builder: (_, t, child) => ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Align(heightFactor: 0.4 + 0.6 * t, child: child),
      ),
      child: Container(
        width: double.infinity,
        color: go.color,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SplitRing(people: ride.people, color: go.on),
                const SizedBox(width: 20),
                Expanded(child: Text(saved, style: text.headlineMedium)),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${ride.people} people shared one $vehicle instead of taking '
              '${ride.people}. ${party.place.name} to ${party.dropLabel}'
              '${minutes > 0 ? ' in $minutes min' : ''}.',
              style: text.bodyLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Compared with paying the whole ${rupees(ride.fare)} alone.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: go.on,
                side: BorderSide(color: go.on),
              ),
              onPressed: () => SharePlus.instance.share(
                // No route or names, so posting it gives nothing away.
                ShareParams(text: '$saved by sharing a ride with Huddle.'),
              ),
              icon: const Icon(Icons.share_outlined),
              label: const Text('Share'),
            ),
          ],
        ),
      ),
    );
  }
}
