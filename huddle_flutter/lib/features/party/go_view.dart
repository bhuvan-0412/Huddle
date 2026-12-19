import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/email_verified_badge.dart';
import '../../widgets/journey_bar.dart';
import '../../widgets/rings.dart';
import '../voice/driver_screen.dart';
import 'chat_screen.dart';
import 'fare_line.dart';
import 'member_row.dart';
import 'party_screen.dart';
import 'ride_links.dart';
import 'vehicle_card.dart';

/// Every member's phone turns the same colour so they can find each other.
class GoView extends ConsumerWidget {
  const GoView({super.key, required this.detail});

  final PartyDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final party = detail.party;
    final me = detail.me;
    final area = party.area;
    final go = goPalette[(detail.colorIndex ?? 0) % goPalette.length];
    final text = Theme.of(
      context,
    ).textTheme.apply(bodyColor: go.on, displayColor: go.on);
    final share = detail.share;
    final here = me.status == MemberStatus.here;
    final alone = detail.members.length < 2;
    final missing = [
      for (final m in detail.members)
        if (!m.isLeader && m.status != MemberStatus.here) m.shownName,
    ];
    final solid = FilledButton.styleFrom(
      backgroundColor: go.on,
      foregroundColor: go.on == Colors.white ? HuddleColors.ink : Colors.white,
      disabledBackgroundColor: go.on.withValues(alpha: 0.25),
      disabledForegroundColor: go.on,
    );
    final outline = OutlinedButton.styleFrom(
      foregroundColor: go.on,
      side: BorderSide(color: go.on),
    );
    return Scaffold(
      backgroundColor: go.color,
      bottomNavigationBar: BottomActions(
        children: [
          if (me.isLeader && party.openAtMeet)
            ActionButton(
              label: 'Wait 3 min',
              outlined: true,
              style: outline,
              onPressed: () => client.party.wait(party.id, 3),
            ),
          if (me.isLeader)
            ActionButton(
              label: alone
                  ? 'Start ride alone'
                  : missing.isEmpty
                  ? "We're all in, start"
                  : 'Waiting for ${missing.join(' and ')}',
              style: solid,
              onPressed: missing.isEmpty
                  ? () => client.party.startRide(party.id)
                  : null,
            )
          else
            ActionButton(
              label: here
                  ? "You're checked in"
                  : "I'm here, and ${rupees(share)} is fine",
              icon: here ? Icons.check : null,
              style: solid,
              onPressed: here ? null : () => client.party.imHere(party.id),
            ),
        ],
      ),
      body: SafeArea(
        child: PhoneWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              JourneyBar(step: JourneyStep.meet, color: go.on),
              if (party.practice) ...[
                const SizedBox(height: 12),
                PracticeBanner(color: go.on),
              ],
              const SizedBox(height: 20),
              Text(
                'Meet at ${party.place.name}',
                style: text.displaySmall,
              ),
              const SizedBox(height: 8),
              if (party.openAtMeet) ...[
                Ticking(
                  builder: (_) {
                    final expired =
                        DateTime.now().toUtc().difference(party.leavesAt) >=
                        const Duration(minutes: 5);
                    final left = minutesUntil(party.leavesAt);
                    return Text(
                      expired
                          ? 'Your party is off the board. Tap Wait 3 min to '
                                'show it again.'
                          : left == 0
                          ? 'Time to leave. Tap Wait 3 min to stay on the '
                                'board.'
                          : 'On the board until ${clock(party.leavesAt)} '
                                '($left min).',
                      style: text.bodyMedium,
                    );
                  },
                ),
                const SizedBox(height: 6),
              ],
              Text(
                alone
                    ? 'Nobody has joined yet. You can still start.'
                    : 'Hold your phone up and look for ${go.name.toLowerCase()} '
                          'screens.',
                style: text.titleMedium,
              ),
              const SizedBox(height: 16),
              // Once there is a ride, its number is the first thing to see.
              if (detail.ridePlate != null) ...[
                VehicleCard(detail: detail),
                const SizedBox(height: 16),
              ],
              if (!alone) ...[
                MeetRings(detail: detail, go: go),
                const SizedBox(height: 16),
              ],
              for (final r in detail.requests) ...[
                RequestRow(
                  key: ValueKey(r.id),
                  member: r,
                  color: go.on,
                  background: go.on.withValues(alpha: 0.12),
                ),
                const SizedBox(height: 8),
              ],
              Text('Then to ${party.dropLabel}', style: text.titleLarge),
              FareLine(detail: detail, color: go.on),
              const SizedBox(height: 16),
              if (detail.ridePlate == null) ...[
                VehicleCard(detail: detail),
                const SizedBox(height: 16),
              ],
              for (final m in detail.members)
                MemberRow(
                  key: ValueKey(m.id),
                  member: m,
                  color: go.on,
                  status: m.isLeader
                      ? 'Here'
                      : m.status == MemberStatus.here
                      ? 'Here, fine with the fare'
                      : null,
                  actions: [
                    if (!m.isMe)
                      ActionButton(
                        label: 'Find',
                        outlined: true,
                        style: outline,
                        onPressed: () async {
                          await client.party.find(party.id, m.id);
                          if (context.mounted) {
                            showMessage(
                              context,
                              "${m.shownName}'s phone is flashing.",
                            );
                          }
                        },
                      ),
                  ],
                ),
              const SizedBox(height: 20),
              if (me.isLeader) ...[
                for (final m in detail.members)
                  if (!m.isLeader && m.status != MemberStatus.here)
                    TextButton(
                      style: TextButton.styleFrom(foregroundColor: go.on),
                      onPressed: () => _confirmLeaveBehind(context, m),
                      child: Text('Go without ${m.shownName}'),
                    ),
                const SizedBox(height: 16),
              ],
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    style: outline,
                    onPressed: () => push(context, ChatScreen(party: party)),
                    icon: const Icon(Icons.chat_outlined),
                    label: const Text('Chat'),
                  ),
                  OutlinedButton.icon(
                    style: outline,
                    onPressed: () => push(context, DriverScreen(area: area)),
                    icon: const Icon(Icons.translate),
                    label: const Text('Talk to driver'),
                  ),
                  OutlinedButton.icon(
                    style: outline,
                    onPressed: () => showShareTrip(context, party.id),
                    icon: const Icon(Icons.shield_outlined),
                    label: const Text('Share trip'),
                  ),
                  ActionButton(
                    label: 'Leave party',
                    outlined: true,
                    style: outline,
                    onPressed: () => confirmLeave(context, ref, detail),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLeaveBehind(BuildContext context, PublicMember m) =>
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Go without ${m.shownName}?'),
          content: const Text(
            'The share is split between fewer people. If the leaving time and '
            'their arrival time have both passed, it counts as a no-show.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Keep waiting'),
            ),
            ActionButton(
              label: 'Go without them',
              onPressed: () async {
                final navigator = Navigator.of(context);
                await client.party.leaveBehind(m.id);
                navigator.pop();
              },
            ),
          ],
        ),
      );
}
