import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:huddle_client/huddle_client.dart';

/// Plays the server's speech, or lets the phone speak the text itself.
class VoicePlayer {
  final _audio = AudioPlayer();
  final _tts = FlutterTts();

  /// Returns false when this phone has no voice for the language.
  Future<bool> play(VoiceClip clip) async {
    await stop();
    final audio = clip.audio;
    if (audio != null) {
      try {
        await _audio.play(
          BytesSource(Uint8List.sublistView(audio), mimeType: 'audio/wav'),
        );
        return true;
      } catch (_) {
        // Fall through to the phone's own voice.
      }
    }
    final locale = '${clip.language.name}-IN';
    if (await _tts.isLanguageAvailable(locale) != true) return false;
    await _tts.setLanguage(locale);
    await _tts.speak(clip.text);
    return true;
  }

  Future<void> stop() async {
    await _audio.stop();
    await _tts.stop();
  }

  void dispose() {
    _audio.dispose();
    _tts.stop();
  }
}
