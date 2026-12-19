import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/party.dart';
import '../../widgets/common.dart';

/// Party chat with one-tap replies.
class ChatPanel extends ConsumerStatefulWidget {
  const ChatPanel({super.key, required this.partyId, this.readOnly = false});

  final int partyId;

  /// The ride is over: messages can be read but not sent.
  final bool readOnly;

  @override
  ConsumerState<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends ConsumerState<ChatPanel> {
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send(String text, {bool typed = false}) async {
    if (text.trim().isEmpty) return;
    if (typed) _message.clear();
    try {
      await client.chat.send(widget.partyId, text);
    } catch (error) {
      if (!mounted) return;
      // Give the words back so nothing is lost.
      if (typed && _message.text.isEmpty) _message.text = text;
      showMessage(context, messageOf(error));
    }
  }

  Widget _messages() {
    final chat = ref.watch(chatProvider(widget.partyId));
    final lines = chat.value;
    if (lines == null) {
      return chat.hasError
          ? StateMessage.error(
              chat.error!,
              () => ref.invalidate(chatProvider(widget.partyId)),
            )
          : const SizedBox.shrink();
    }
    if (lines.isEmpty) {
      return const SingleChildScrollView(
        child: StateMessage(
          title: 'Say hello',
          body:
              'Everyone in the party reads this chat. Quick replies reach each '
              'person in their own language.',
        ),
      );
    }
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      itemCount: lines.length,
      itemBuilder: (_, i) => _Line(lines[lines.length - 1 - i]),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.readOnly) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _messages()),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'This chat closed when the ride ended.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      );
    }
    final quick = ref.watch(quickRepliesProvider).value ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _messages()),
        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: quick.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) => ActionChip(
              label: Text(quick[i]),
              onPressed: () => _send(quick[i]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _message,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (t) => _send(t, typed: true),
                  decoration: const InputDecoration(
                    hintText: 'Message the party',
                    isDense: true,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Send',
                icon: const Icon(Icons.send),
                onPressed: () => _send(_message.text, typed: true),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.line);

  final ChatLine line;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    if (line.memberId == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          line.text,
          style: text.bodySmall,
          textAlign: TextAlign.center,
        ),
      );
    }
    return Align(
      alignment: line.isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: line.isMine ? HuddleColors.lilac : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!line.isMine)
              Text(
                line.senderName ?? 'Left the party',
                style: text.labelMedium,
              ),
            Text(line.text, style: text.bodyMedium),
            if (line.original != null)
              Text(line.original!, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}
