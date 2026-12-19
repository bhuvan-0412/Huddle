import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/rings.dart';
import '../voice/driver_screen.dart';
import 'chat_screen.dart';
import 'fare_line.dart';
import 'member_row.dart';
import 'party_screen.dart';
import 'ride_links.dart';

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
      body: SafeArea(
        child: PhoneWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              Text(
                'Meet at ${party.place.name}',
                style: text.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Hold your phone up and look for ${go.name.toLowerCase()} '
                'screens.',
                style: text.titleMedium,
              ),
              const SizedBox(height: 16),
              MeetRings(detail: detail, go: go),
              const SizedBox(height: 16),
              Text('Then to ${party.dropLabel}', style: text.titleLarge),
              FareLine(detail: detail, color: go.on),
              const SizedBox(height: 16),
              if (!me.isLeader)
                ActionButton(
                  label: here
                      ? "You're checked in"
                      : "I'm here, and ${rupees(share)} is fine",
                  icon: here ? Icons.check : null,
                  style: solid,
                  onPressed: here ? null : () => client.party.imHere(party.id),
                ),
              const SizedBox(height: 16),
              for (final m in detail.members)
                MemberRow(
                  key: ValueKey(m.id),
                  member: m,
                  color: go.on,
                  status: m.isLeader
                      ? 'Getting the ride'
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
                Text('Get one ride for everyone', style: text.titleMedium),
                Text(
                  'Book in another app, or stop an auto.',
                  style: text.bodyMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final app in RideApp.values)
                      ActionButton(
                        label: app.label,
                        outlined: true,
                        style: outline,
                        onPressed: () => app.open(party),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                ActionButton(
                  label: missing.isEmpty
                      ? 'We have a ride, start'
                      : 'Waiting for ${missing.join(' and ')}',
                  style: solid,
                  onPressed: missing.isEmpty
                      ? () => client.party.startRide(party.id)
                      : null,
                ),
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
