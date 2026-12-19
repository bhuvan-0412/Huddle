import 'package:huddle_client/huddle_client.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/email_verified_badge.dart';

/// Someone in the party: their name, when they'll be there, and their record.
class MemberRow extends StatelessWidget {
  const MemberRow({
    super.key,
    required this.member,
    this.status,
    this.actions = const [],
    this.color,
  });

  final PublicMember member;

  /// Replaces the arrival time.
  final String? status;
  final List<Widget> actions;

  /// Text colour on a coloured screen.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final history = historyOf(member);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      [
                        member.isMe
                            ? '${member.shownName} (you)'
                            : member.shownName,
                        if (member.isLeader) 'leader',
                      ].join(', '),
                      style: text.labelLarge!.copyWith(color: color),
                    ),
                    if (member.emailVerified) EmailVerifiedBadge(color: color),
                  ],
                ),
                Ticking(
                  builder: (_) {
                    final minutes = minutesUntil(member.etaAt);
                    return Text(
                      [
                        status ??
                            (minutes == 0
                                ? 'Should be there now'
                                : 'There in ~$minutes min'),
                        history,
                      ].join('. '),
                      style: text.bodySmall!.copyWith(color: color),
                    );
                  },
                ),
              ],
            ),
          ),
          ...actions,
          if (!member.isMe && !member.practice)
            SafetyMenu(member: member, color: color),
        ],
      ),
    );
  }
}

/// Someone asking to join, shared between Gather and Meet.
class RequestRow extends StatelessWidget {
  const RequestRow({
    super.key,
    required this.member,
    this.color,
    this.background,
  });

  final PublicMember member;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final outline = color == null
        ? null
        : OutlinedButton.styleFrom(
            foregroundColor: color,
            side: BorderSide(color: color!),
          );
    final solid = color == null
        ? null
        : FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: color == Colors.white
                ? HuddleColors.ink
                : Colors.white,
          );
    return Container(
      color: background ?? HuddleColors.panel,
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
      child: MemberRow(
        member: member,
        color: color,
        status: minutesUntil(member.etaAt) < 1
            ? 'Wants to join, should be there now'
            : 'Wants to join, there in ~${minutesUntil(member.etaAt)} min',
        actions: [
          ActionButton(
            label: 'No',
            outlined: true,
            style: outline,
            onPressed: () => client.party.decline(member.id),
          ),
          const SizedBox(width: 8),
          ActionButton(
            label: 'Accept',
            style: solid,
            onPressed: () => client.party.approve(member.id),
          ),
        ],
      ),
    );
  }
}

/// Report or block, next to every other person in the party.
class SafetyMenu extends StatelessWidget {
  const SafetyMenu({super.key, required this.member, this.color});

  final PublicMember member;
  final Color? color;

  @override
  Widget build(BuildContext context) => PopupMenuButton<Widget>(
    tooltip: 'Report or block ${member.shownName}',
    icon: Icon(Icons.more_vert, color: color),
    onSelected: (dialog) =>
        showDialog<void>(context: context, builder: (_) => dialog),
    itemBuilder: (_) => [
      PopupMenuItem(
        value: _ReportDialog(member: member),
        child: const Text('Report'),
      ),
      PopupMenuItem(
        value: _BlockDialog(member: member),
        child: const Text('Block'),
      ),
    ],
  );
}

class _BlockDialog extends StatelessWidget {
  const _BlockDialog({required this.member});

  final PublicMember member;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Block ${member.shownName}?'),
    content: const Text(
      "You won't see each other's parties or be able to join them. They aren't "
      "told. They stay in this party, so leave it if you don't feel safe.",
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      ActionButton(
        label: 'Block',
        onPressed: () async {
          final navigator = Navigator.of(context);
          final messenger = ScaffoldMessenger.of(context);
          await client.safety.block(member.id);
          navigator.pop();
          messenger.showSnackBar(
            SnackBar(content: Text('${member.shownName} is blocked.')),
          );
        },
      ),
    ],
  );
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog({required this.member});

  final PublicMember member;

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _note = TextEditingController();
  ReportReason _reason = ReportReason.feltUnsafe;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final name = widget.member.shownName;
    await client.safety.report(widget.member.id, _reason, _note.text);
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text('Report saved. $name is blocked.')),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Report ${widget.member.shownName}'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'In danger right now? Call 112 first. Reporting also blocks them.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (reason, label) in const [
                (ReportReason.feltUnsafe, 'Felt unsafe'),
                (ReportReason.harassment, 'Harassment'),
                (ReportReason.fakeProfile, "Isn't who they say"),
                (ReportReason.other, 'Something else'),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _reason == reason,
                  onSelected: (_) => setState(() => _reason = reason),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'What happened? (optional)',
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      ActionButton(label: 'Send report', onPressed: _send),
    ],
  );
}
