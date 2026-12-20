import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/party.dart';
import '../../providers/session.dart';
import '../../widgets/common.dart';
import '../voice/driver_screen.dart';
import '../voice/voice_player.dart';

/// Puts a typed message into the reader's language, with speech, using Gnani.
final chatTranslatorProvider =
    Provider<Future<VoiceClip> Function(String, AppLanguage)>(
      (_) => client.voice.translateText,
    );

/// The language a message is written in, judged by its letters.
AppLanguage writtenIn(String text) {
  for (final rune in text.runes) {
    if (rune >= 0x0900 && rune <= 0x097F) return AppLanguage.hi;
    if (rune >= 0x0C00 && rune <= 0x0C7F) return AppLanguage.te;
  }
  return AppLanguage.en;
}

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
              'Quick replies are translated for everyone. Tap Translate on '
              'other messages.',
        ),
      );
    }
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      itemCount: lines.length,
      itemBuilder: (_, i) {
        final line = lines[lines.length - 1 - i];
        return _Line(line, key: ValueKey(line.id));
      },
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
  const _Line(this.line, {super.key});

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
              Text(line.original!, style: text.bodySmall)
            else if (!line.isMine)
              _Translate(line.text),
          ],
        ),
      ),
    );
  }
}

/// Offers a translation when a message isn't in the reader's language. Nothing
/// is sent for translation until they ask.
class _Translate extends ConsumerStatefulWidget {
  const _Translate(this.message);

  final String message;

  @override
  ConsumerState<_Translate> createState() => _TranslateState();
}

class _TranslateState extends ConsumerState<_Translate> {
  VoicePlayer? _player;
  VoiceClip? _clip;
  bool _busy = false;

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  Future<void> _translate(AppLanguage language) async {
    setState(() => _busy = true);
    try {
      final clip = await ref.read(chatTranslatorProvider)(
        widget.message,
        language,
      );
      if (mounted) setState(() => _clip = clip);
    } catch (error) {
      if (mounted) showMessage(context, messageOf(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _listen(VoiceClip clip) async {
    final spoken = await (_player ??= VoicePlayer()).play(clip);
    if (!spoken && mounted) {
      showMessage(
        context,
        'No ${languageName(clip.language)} voice on this phone.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final language =
        ref.watch(profileProvider).value?.language ?? AppLanguage.en;
    final clip = _clip;
    if (clip != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Semantics(
              liveRegion: true,
              child: Text(
                clip.text,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Listen',
            icon: const Icon(Icons.volume_up_outlined),
            onPressed: () => _listen(clip),
          ),
        ],
      );
    }
    if (writtenIn(widget.message) == language ||
        !(ref.watch(canTranslateProvider).value ?? false)) {
      return const SizedBox.shrink();
    }
    return TextButton.icon(
      onPressed: _busy ? null : () => _translate(language),
      icon: const Icon(Icons.translate, size: 18),
      label: Text(_busy ? 'Translating…' : 'Translate'),
    );
  }
}
