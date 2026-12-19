import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../widgets/board_row.dart';
import '../../widgets/common.dart';
import '../../widgets/email_verified_badge.dart';
import '../../widgets/journey_bar.dart';
import 'chat_panel.dart';
import 'fare_line.dart';
import 'member_row.dart';
import 'party_screen.dart';

/// Seats are filling: who is coming, when, and the chat.
class FormingView extends ConsumerWidget {
  const FormingView({super.key, required this.detail});

  final PartyDetail detail;

  Future<void> _changeEta(BuildContext context) async {
    final minutes = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Field(
            label: "I'll be there in",
            hint: 'Your own estimate. Everyone in the party sees it.',
            child: MinutesPicker(
              options: const [0, 2, 5, 10, 15, 20, 30],
              value: null,
              onChanged: (m) => Navigator.of(context).pop(m),
            ),
          ),
        ),
      ),
    );
    if (minutes != null) {
      await client.party.updateEta(detail.party.id, minutes);
    }
  }

  /// Runs an action from a text button, reporting any failure.
  Future<void> _try(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (error) {
      if (context.mounted) showMessage(context, messageOf(error));
    }
  }

  Future<void> _confirmSoloGo(BuildContext context, PartyView party) =>
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Start without anyone?'),
          content: Text(
            "You'd pay the full ${rupees(party.quotedFare)}. Your party stays "
            'on the board, so someone nearby can still join until you start '
            'the ride.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Keep waiting'),
            ),
            ActionButton(
              label: 'Go anyway',
              onPressed: () async {
                final navigator = Navigator.of(context);
                await client.party.go(party.id);
                navigator.pop();
              },
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final party = detail.party;
    final waiting = detail.me.status == MemberStatus.requested;
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final alone = detail.members.length < 2;
    final canPractice =
        party.place.demo && detail.me.isLeader && alone && !party.practice;
    return Scaffold(
      appBar: AppBar(
        title: Text(party.dropLabel),
        actions: [
          TextButton(
            onPressed: () =>
                _try(context, () => confirmLeave(context, ref, detail)),
            child: Text(waiting ? 'Take back' : 'Leave'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: PhoneWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!typing)
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: JourneyBar(step: JourneyStep.gather),
              ),
            if (party.practice)
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 4),
                child: PracticeBanner(),
              ),
            _Departure(detail: detail),
            const Divider(),
            if (waiting)
              StateMessage(
                title: 'Waiting for ${party.leaderName} to say yes',
                body:
                    "You'll go straight into the party. If it leaves first, "
                    'you can look for another.',
              )
            else ...[
              if (!typing) ...[
                for (final r in detail.requests)
                  RequestRow(key: ValueKey(r.id), member: r),
                if (canPractice)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                    child: ActionButton(
                      label: 'Add practice riders',
                      outlined: true,
                      onPressed: () => client.party.practice(party.id),
                    ),
                  ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 196),
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
                    children: [
                      for (final m in detail.members)
                        MemberRow(
                          key: ValueKey(m.id),
                          member: m,
                          actions: [
                            if (m.isMe)
                              TextButton(
                                onPressed: () =>
                                    _try(context, () => _changeEta(context)),
                                child: const Text('Change time'),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
                const Divider(),
              ],
              Expanded(child: ChatPanel(partyId: party.id)),
            ],
          ],
        ),
      ),
      bottomNavigationBar: !detail.me.isLeader || typing
          ? null
          : BottomActions(
              children: [
                ActionButton(
                  label: 'Wait 3 min',
                  outlined: true,
                  onPressed: () => client.party.wait(party.id, 3),
                ),
                ActionButton(
                  label: alone ? 'Go anyway' : 'Go',
                  onPressed: alone
                      ? () => _confirmSoloGo(context, party)
                      : () => client.party.go(party.id),
                ),
              ],
            ),
    );
  }
}

/// When and where the party leaves. Lights up when the leader waits.
class _Departure extends StatelessWidget {
  const _Departure({required this.detail});

  final PartyDetail detail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final party = detail.party;
    return Flash(
      trigger: (party.leavesAt, party.quotedFare),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Ticking(
                    builder: (_) {
                      final minutes = minutesUntil(party.leavesAt);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            minutes == 0
                                ? 'Time to leave'
                                : 'Leaves in $minutes min',
                            style: text.titleLarge,
                          ),
                          Text(
                            '${clock(party.leavesAt)} from ${party.place.name}',
                            style: text.bodySmall,
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Seats(party: party),
              ],
            ),
            FareLine(detail: detail),
          ],
        ),
      ),
    );
  }
}
