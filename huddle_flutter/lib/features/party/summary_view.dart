import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:share_plus/share_plus.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/party.dart';
import '../../widgets/common.dart';
import '../../widgets/email_verified_badge.dart';
import '../../widgets/journey_bar.dart';
import '../../widgets/rings.dart';
import 'chat_screen.dart';
import 'member_row.dart';
import 'ride_view.dart';
import 'vehicle_card.dart';

/// The end of the ride, on every phone at once: what it saved, who to pay,
/// then reaching the final destination.
class SummaryView extends ConsumerWidget {
  const SummaryView({super.key, required this.detail});

  final PartyDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final party = detail.party;
    final payer = payerIn(detail);
    final share = rupees(detail.share);
    final reached = detail.me.status == MemberStatus.reached;
    final solo = detail.members.length < 2;
    final dismiss = ref.read(partyProvider.notifier).dismiss;
    return Scaffold(
      bottomNavigationBar: BottomActions(
        children: [
          if (reached)
            ActionButton(label: 'Done', onPressed: dismiss)
          else
            ReachedButton(detail: detail),
        ],
      ),
      body: SafeArea(
        child: PhoneWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              const JourneyBar(step: JourneyStep.destination),
              if (party.practice) ...[
                const SizedBox(height: 12),
                const PracticeBanner(),
              ],
              const SizedBox(height: 20),
              switch (ref.watch(summaryProvider(party.id))) {
                AsyncValue(value: final ride?) when solo => _SoloSummary(
                  ride: ride,
                  detail: detail,
                ),
                AsyncValue(value: final ride?) => _Saved(
                  ride: ride,
                  detail: detail,
                ),
                AsyncValue(:final error?) => StateMessage.error(
                  error,
                  () => ref.invalidate(summaryProvider(party.id)),
                ),
                _ => const LoadingRows(),
              },
              if (!solo) ...[
                const SizedBox(height: 24),
                Text(
                  payer.isMe
                      ? 'Everyone pays you $share'
                      : 'Pay ${payer.shownName} $share',
                  style: text.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Cash or any payment app, at the drop. Huddle never handles '
                  'the money.',
                  style: text.bodyMedium,
                ),
                const SizedBox(height: 20),
                Text(
                  payer.isMe && !party.practice
                      ? 'Did everyone pay you?'
                      : 'You rode with',
                  style: text.titleMedium,
                ),
                if (payer.isMe &&
                    detail.members.any((m) => !m.isMe && !m.practice))
                  Text(
                    'Marking someone unpaid shows on their track record. You '
                    'can undo it here.',
                    style: text.bodySmall,
                  ),
                for (final m in detail.members)
                  if (!m.isMe)
                    MemberRow(
                      key: ValueKey(m.id),
                      member: m,
                      status: payer.isMe && !m.practice
                          ? (m.unpaidHere ? 'Marked unpaid' : 'Counted as paid')
                          : m.status == MemberStatus.reached
                          ? 'Reached'
                          : 'Not there yet',
                      actions: [
                        if (payer.isMe && !m.practice)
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
              ],
              const SizedBox(height: 16),
              if (!reached) ...[
                Text(
                  "Tap I've reached once you're at your own destination, not "
                  'just at the drop. Your shared trip stays live until then.',
                  style: text.bodySmall,
                ),
                ActionButton(
                  label: 'Close without confirming',
                  outlined: true,
                  onPressed: dismiss,
                ),
              ],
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

class _SoloSummary extends StatelessWidget {
  const _SoloSummary({required this.ride, required this.detail});

  final RideSummary ride;
  final PartyDetail detail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final minutes = ride.minutes ?? 0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: HuddleColors.panel,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: HuddleColors.edge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('You rode alone this time', style: text.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Fare paid: ${rupees(ride.fare)}'
            '${minutes > 0 ? ', $minutes min' : ''}.',
            style: text.bodyLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Solo rides do not change your shared ride count.',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Saved extends StatelessWidget {
  const _Saved({required this.ride, required this.detail});

  final RideSummary ride;
  final PartyDetail detail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final party = detail.party;
    final saved = rupees(ride.savedEach);
    final minutes = ride.minutes ?? 0;
    return Column(
      children: [
        ClosedRing(
          members: detail.members,
          top: 'You saved',
          amount: saved,
          go: goPalette[(detail.colorIndex ?? 0) % goPalette.length],
        ),
        const SizedBox(height: 12),
        Text(
          '${ride.people} people, one ${vehicleInText(party.vehicle)}'
          '${minutes > 0 ? ', $minutes min' : ''}. Alone, you would have paid '
          'the whole ${rupees(ride.fare)}.',
          textAlign: TextAlign.center,
          style: text.bodyLarge,
        ),
        if (!party.practice)
          TextButton.icon(
            onPressed: () => SharePlus.instance.share(
              // No route or names, so posting it gives nothing away.
              ShareParams(
                text: 'I saved $saved by sharing a ride with Huddle.',
              ),
            ),
            icon: const Icon(Icons.share_outlined),
            label: const Text('Share this'),
          ),
      ],
    );
  }
}
