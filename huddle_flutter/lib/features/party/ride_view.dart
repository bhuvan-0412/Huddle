import 'package:huddle_client/huddle_client.dart';

import '../../client.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../voice/driver_screen.dart';
import 'chat_screen.dart';
import 'fare_line.dart';
import 'member_row.dart';
import 'ride_links.dart';

/// On the way: talk to the driver, share the trip, then finish together.
class RideView extends StatelessWidget {
  const RideView({super.key, required this.detail});

  final PartyDetail detail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final party = detail.party;
    return Scaffold(
      appBar: AppBar(title: const Text('On the way')),
      body: PhoneWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('To ${party.dropLabel}', style: text.titleLarge),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 12, 12),
              decoration: BoxDecoration(
                color: HuddleColors.lilac,
                borderRadius: BorderRadius.circular(28),
              ),
              child: FareLine(detail: detail),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () =>
                      push(context, DriverScreen(area: party.area)),
                  icon: const Icon(Icons.translate),
                  label: const Text('Talk to driver'),
                ),
                OutlinedButton.icon(
                  onPressed: () => showShareTrip(context, party.id),
                  icon: const Icon(Icons.shield_outlined),
                  label: const Text('Share trip'),
                ),
                OutlinedButton.icon(
                  onPressed: () => push(context, ChatScreen(party: party)),
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('Chat'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            for (final m in detail.members)
              MemberRow(
                key: ValueKey(m.id),
                member: m,
                status: m.status == MemberStatus.reached
                    ? 'Reached'
                    : 'On the way',
              ),
            const SizedBox(height: 20),
            if (detail.me.isLeader) ...[
              ActionButton(
                label: 'Finish ride',
                onPressed: () => client.party.finish(party.id),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap at the drop. Everyone sees what they owe you and the '
                'ride summary.',
                style: text.bodySmall,
              ),
              const SizedBox(height: 16),
            ],
            ReachedButton(detail: detail, outlined: detail.me.isLeader),
          ],
        ),
      ),
    );
  }
}

/// Tells the emergency contact this person is home.
class ReachedButton extends StatelessWidget {
  const ReachedButton({super.key, required this.detail, this.outlined = false});

  final PartyDetail detail;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final reached = detail.me.status == MemberStatus.reached;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ActionButton(
          label: reached ? "You've reached" : "I've reached safely",
          icon: reached ? Icons.check : null,
          outlined: outlined,
          onPressed: reached
              ? null
              : () => client.party.reached(detail.party.id),
        ),
        if (!reached) ...[
          const SizedBox(height: 8),
          Text(
            'Tap when you are home, not just at the drop. Your shared trip '
            'stays live until then.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
