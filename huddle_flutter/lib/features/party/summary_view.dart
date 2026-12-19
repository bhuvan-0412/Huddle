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
import 'look_back_screen.dart';
import 'member_row.dart';
import 'party_screen.dart';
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
      appBar: partyBar(ref, detail),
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
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              JourneyBar(
                step: JourneyStep.destination,
                onLookBack: (s) => lookBack(context, detail, s),
              ),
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
              if (!solo && !party.practice) _Again(partyId: party.id),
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
                  'Pay by cash or any app.',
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
                    'Unpaid shows on their record. You can undo it.',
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
                  "Tap I've reached at your own stop. It ends your shared trip.",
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

/// One tap that tells us whether sharing worked for them.
class _Again extends ConsumerWidget {
  const _Again({required this.partyId});

  final int partyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ride = ref.watch(summaryProvider(partyId)).value;
    if (ride == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    Future<void> answer(bool again) async {
      await client.ride.feedback(partyId, again);
      ref.invalidate(summaryProvider(partyId));
    }

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: ride.again != null
          ? Text(
              'Thanks for telling us.',
              textAlign: TextAlign.center,
              style: text.titleMedium,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Would you use Huddle again?',
                  textAlign: TextAlign.center,
                  style: text.titleMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ActionButton(
                        label: 'Yes',
                        outlined: true,
                        onPressed: () => answer(true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ActionButton(
                        label: 'No',
                        outlined: true,
                        onPressed: () => answer(false),
                      ),
                    ),
                  ],
                ),
              ],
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
            'Solo rides don\u2019t count as shared.',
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
