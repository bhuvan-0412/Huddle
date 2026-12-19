import 'package:huddle_client/huddle_client.dart';

import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/journey_bar.dart';
import 'chat_screen.dart';
import 'fare_line.dart';
import 'member_row.dart';
import 'vehicle_card.dart';

/// Opens a part of the ride that is already over.
void lookBack(BuildContext context, PartyDetail detail, JourneyStep step) =>
    push(context, LookBackScreen(detail: detail, step: step));

/// An earlier part of the ride, to read only. The ride itself doesn't move.
class LookBackScreen extends StatelessWidget {
  const LookBackScreen({super.key, required this.detail, required this.step});

  final PartyDetail detail;
  final JourneyStep step;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final party = detail.party;
    final payer = payerIn(detail);
    final plate = ('Number plate', detail.ridePlate ?? 'Not added');
    final facts = switch (step) {
      JourneyStep.gather => [
        ('From', party.place.name),
        ('Drop', party.dropLabel),
        ('Leaving time', clock(party.leavesAt)),
        ('Vehicle', vehicleName(party.vehicle)),
        (
          'Who could join',
          [
            party.joinMode == JoinMode.instant
                ? 'Anyone who fits'
                : 'Riders the leader approved',
            if (party.womenOnly) 'women only',
          ].join(', '),
        ),
      ],
      JourneyStep.meet => [
        ('Pickup', party.place.name),
        plate,
        ('Pays the driver', payer.isMe ? 'You' : payer.shownName),
      ],
      _ => [
        ('From', party.place.name),
        ('Drop', party.dropLabel),
        ('Vehicle', vehicleName(party.vehicle)),
        plate,
      ],
    };
    return Scaffold(
      appBar: PhoneBar(title: Text(step.label)),
      body: PhoneWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(
              "This part is done, so you can't change it here.",
              style: text.bodyMedium,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: HuddleColors.edge),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (label, value) in facts)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: text.bodySmall),
                          Text(value, style: text.titleMedium),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FareLine(detail: detail, readOnly: true),
            const SizedBox(height: 12),
            Text('Riders', style: text.titleLarge),
            for (final m in detail.members)
              MemberRow(
                key: ValueKey(m.id),
                member: m,
                status: switch (m.status) {
                  MemberStatus.reached => 'Reached',
                  MemberStatus.here => 'Checked in',
                  _ => m.isLeader ? 'Started the party' : 'Joined',
                },
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => push(context, ChatScreen(party: party)),
              icon: const Icon(Icons.chat_outlined),
              label: const Text('Open the chat'),
            ),
          ],
        ),
      ),
    );
  }
}
