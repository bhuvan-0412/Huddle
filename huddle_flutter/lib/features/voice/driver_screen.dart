import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:huddle_client/huddle_client.dart';
import 'package:record/record.dart';

import '../../client.dart';
import '../../core/format.dart';
import '../../core/material.dart';
import '../../core/theme.dart';
import '../../core/wav.dart';
import '../../providers/session.dart';
import '../../widgets/common.dart';
import 'voice_player.dart';

final canTranslateProvider = FutureProvider.autoDispose<bool>(
  (ref) => client.voice.canTranslate(),
);

enum _Speaker { me, driver }

/// Quick phrases that always work, and press-to-talk when it is switched on.
class DriverScreen extends ConsumerStatefulWidget {
  const DriverScreen({super.key, required this.area});

  final Area? area;

  @override
  ConsumerState<DriverScreen> createState() => _DriverScreenState();
}

class _DriverScreenState extends ConsumerState<DriverScreen> {
  static const _maxSeconds = 14;

  final _player = VoicePlayer();
  final _recorder = AudioRecorder();
  final _typed = TextEditingController();
  AppLanguage _driver = AppLanguage.te;
  VoiceClip? _clip;
  bool _noVoice = false;

  /// Whose button is held down.
  _Speaker? _holding;
  bool _translating = false;
  Future<void>? _starting;
  StreamSubscription<Uint8List>? _mic;
  final _pcm = BytesBuilder();
  Timer? _limit;

  @override
  void dispose() {
    _limit?.cancel();
    _mic?.cancel();
    _recorder.dispose();
    _player.dispose();
    _typed.dispose();
    super.dispose();
  }

  Future<void> _show(VoiceClip clip) async {
    if (!mounted) return;
    setState(() {
      _clip = clip;
      _noVoice = false;
    });
    final spoken = await _player.play(clip);
    if (mounted && !spoken) setState(() => _noVoice = true);
  }

  Future<void> _phrase(PhraseKey key) async =>
      _show(await client.voice.phrase(key, _driver, areaId: widget.area?.id));

  void _press(_Speaker speaker) {
    if (_holding != null || _translating) return;
    setState(() => _holding = speaker);
    _starting = _startRecording();
  }

  Future<void> _startRecording() async {
    try {
      await _player.stop();
      if (!await _recorder.hasPermission()) {
        throw HuddleException(
          message:
              'Huddle needs the microphone to hear you. Allow it in settings, '
              'or type below.',
        );
      }
      _pcm.clear();
      final stream = await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: recordingRate,
          numChannels: 1,
        ),
      );
      _mic = stream.listen(_pcm.add);
      _limit = Timer(const Duration(seconds: _maxSeconds), _release);
    } catch (error) {
      if (!mounted) return;
      setState(() => _holding = null);
      showMessage(
        context,
        error is HuddleException
            ? error.message
            : "The microphone isn't available. Type below instead.",
      );
    }
  }

  Future<void> _release() async {
    if (_holding == null || _translating) return;
    setState(() => _translating = true);
    // A quick tap can end before the microphone has opened.
    await _starting;
    final speaker = _holding;
    _limit?.cancel();
    try {
      if (speaker == null) return;
      await _recorder.stop();
      await _mic?.cancel();
      final pcm = _pcm.takeBytes();
      if (pcm.length < recordingRate) {
        throw HuddleException(message: 'Hold the button while you speak.');
      }
      final mine = ref.read(profileProvider).value?.language ?? AppLanguage.en;
      final clip = speaker == _Speaker.me
          ? await client.voice.translate(wavFromPcm(pcm), _driver, source: mine)
          : await client.voice.translate(wavFromPcm(pcm), mine);
      // Answer the driver in the language they actually speak.
      final heard = clip.heardLanguage;
      if (speaker == _Speaker.driver && heard != null && mounted) {
        setState(() => _driver = heard);
      }
      unawaited(_show(clip));
    } catch (error) {
      if (mounted) showMessage(context, messageOf(error));
    } finally {
      if (mounted) {
        setState(() {
          _holding = null;
          _translating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final live = ref.watch(canTranslateProvider).value ?? false;
    return Scaffold(
      appBar: AppBar(title: const Text('Talk to the driver')),
      body: PhoneWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _spoken(text),
            const SizedBox(height: 24),
            Field(
              label: 'The driver speaks',
              child: Wrap(
                spacing: 8,
                children: [
                  for (final l in const [
                    AppLanguage.te,
                    AppLanguage.hi,
                    AppLanguage.en,
                  ])
                    ChoiceChip(
                      label: Text(languageName(l)),
                      selected: _driver == l,
                      onSelected: (_) => setState(() => _driver = l),
                    ),
                ],
              ),
            ),
            Field(
              label: 'Quick phrases',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  for (final (key, label) in [
                    if (widget.area != null)
                      (PhraseKey.goTo, 'Go to ${widget.area!.name}'),
                    (PhraseKey.howMuch, 'How much?'),
                    (PhraseKey.useMeter, 'Please use the meter'),
                    (PhraseKey.stopHere, 'Stop here'),
                  ])
                    ActionButton(
                      label: label,
                      outlined: true,
                      onPressed: () => _phrase(key),
                    ),
                ],
              ),
            ),
            if (live) ...[
              Field(
                label: 'Hold to talk',
                hint: 'Your voice is translated, then deleted.',
                child: Row(
                  children: [
                    Expanded(child: _talkButton(_Speaker.me, 'Me')),
                    const SizedBox(width: 12),
                    Expanded(child: _talkButton(_Speaker.driver, 'Driver')),
                  ],
                ),
              ),
              TextField(
                controller: _typed,
                decoration: const InputDecoration(
                  labelText: 'Or type it',
                  helperText: 'Handy on a noisy street.',
                ),
              ),
              const SizedBox(height: 8),
              ActionButton(
                label: 'Translate and say',
                onPressed: () async => _show(
                  await client.voice.translateText(_typed.text, _driver),
                ),
              ),
            ] else
              Text(
                'Live translation is off right now. Quick phrases always work.',
                style: text.bodySmall,
              ),
          ],
        ),
      ),
    );
  }

  /// What was said, large enough to show the driver.
  Widget _spoken(TextTheme text) {
    final clip = _translating ? null : _clip;
    return Container(
      constraints: const BoxConstraints(minHeight: 132),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: HuddleColors.lilac,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (clip == null)
              Text(
                _translating
                    ? 'Translating…'
                    : 'Tap a phrase and hold your phone out to the driver.',
                style: text.titleMedium,
              )
            else ...[
              Text(clip.text, style: text.headlineMedium),
              if (clip.heard != null)
                Text('Heard: ${clip.heard}', style: text.bodyMedium),
              if (_noVoice)
                Text(
                  'This phone has no ${languageName(clip.language)} voice. '
                  'Show the driver this text.',
                  style: text.bodyMedium,
                )
              else
                TextButton.icon(
                  onPressed: () => _show(clip),
                  icon: const Icon(Icons.volume_up),
                  label: const Text('Say it again'),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _talkButton(_Speaker speaker, String label) {
    final on = _holding == speaker && !_translating;
    return Semantics(
      button: true,
      label: '$label, hold to talk',
      // With a screen reader, one tap starts and the next one stops.
      onTap: () => on ? _release() : _press(speaker),
      excludeSemantics: true,
      child: Listener(
        onPointerDown: (_) => _press(speaker),
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _release(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 96,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? HuddleColors.red : HuddleColors.ink,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.mic, color: Colors.white, size: 30),
              const SizedBox(height: 4),
              Text(
                on ? 'Listening' : label,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge!.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
