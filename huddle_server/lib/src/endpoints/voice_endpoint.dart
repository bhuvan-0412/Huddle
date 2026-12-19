import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../business/access.dart';
import '../business/errors.dart';
import '../business/gnani.dart';
import '../business/phrasebook.dart';
import '../generated/protocol.dart';

/// Talking to the driver. Recordings are translated and dropped, never stored.
class VoiceEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// About 15 seconds of 16 kHz mono WAV.
  static const _maxAudioBytes = 500 * 1024;

  /// Whether free speech can be translated. Quick phrases always work.
  Future<bool> canTranslate(Session session) async => Gnani.of(session) != null;

  /// A ready-made phrase. Its speech is generated once, then reused.
  Future<VoiceClip> phrase(
    Session session,
    PhraseKey key,
    AppLanguage language, {
    int? areaId,
  }) async {
    await requireProfile(session);
    var text = driverPhrases[key]![language]!;
    var path = 'phrases/${language.name}/${key.name}';
    if (key == PhraseKey.goTo) {
      final area = areaId == null
          ? null
          : await Area.db.findById(session, areaId);
      if (area == null) fail('Pick a destination first.');
      text = text.replaceAll('{area}', area.name);
      path = '$path-$areaId';
    }
    return VoiceClip(
      text: text,
      language: language,
      audio: await _cachedSpeech(session, '$path.wav', text, language),
    );
  }

  Future<ByteData?> _cachedSpeech(
    Session session,
    String path,
    String text,
    AppLanguage language,
  ) async {
    final gnani = Gnani.of(session);
    if (gnani == null) return null;
    try {
      final exists = await session.storage.fileExists(
        storageId: 'private',
        path: path,
      );
      if (exists) {
        return await session.storage.retrieveFile(
          storageId: 'private',
          path: path,
        );
      }
      final audio = await gnani.speak(text, language);
      await session.storage.storeFile(
        storageId: 'private',
        path: path,
        byteData: audio,
      );
      return audio;
    } catch (error, stackTrace) {
      _warn(session, 'Quick phrase speech failed', error, stackTrace);
      return null;
    }
  }

  /// Speech in, translated speech out. [source] is null for the driver, whose
  /// language is detected.
  Future<VoiceClip> translate(
    Session session,
    ByteData audio,
    AppLanguage target, {
    AppLanguage? source,
  }) async {
    await requireProfile(session);
    if (audio.lengthInBytes > _maxAudioBytes) {
      fail('Keep it under 15 seconds.');
    }
    final gnani = _requireGnani(session);
    final ({String text, AppLanguage language}) heard;
    try {
      heard = await gnani.transcribe(
        audio,
        source == null ? AppLanguage.values : [source],
      );
    } catch (error, stackTrace) {
      _warn(session, 'Transcription failed', error, stackTrace);
      fail('The translator is not responding. Use a quick phrase instead.');
    }
    if (heard.text.isEmpty) {
      fail("Didn't catch that. Hold the button and speak again.");
    }
    return _translated(session, gnani, heard.text, heard.language, target);
  }

  /// The same for typed text, for noisy streets or a blocked microphone.
  Future<VoiceClip> translateText(
    Session session,
    String text,
    AppLanguage target,
  ) async {
    await requireProfile(session);
    final message = text.trim();
    if (message.isEmpty) fail('Type something to translate.');
    if (message.length > 500) fail('Keep it under 500 characters.');
    final ready = lookUpPhrase(message)?[target];
    if (ready != null && !ready.contains('{')) {
      return VoiceClip(text: ready, language: target, heard: message);
    }
    return _translated(
      session,
      _requireGnani(session),
      message,
      languageOf(message),
      target,
    );
  }

  Gnani _requireGnani(Session session) =>
      Gnani.of(session) ??
      fail('Live translation is not set up yet. Use a quick phrase instead.');

  Future<VoiceClip> _translated(
    Session session,
    Gnani gnani,
    String text,
    AppLanguage source,
    AppLanguage target,
  ) async {
    final String translated;
    try {
      translated = source == target
          ? text
          : await gnani.translate(text, target);
    } catch (error, stackTrace) {
      _warn(session, 'Translation failed', error, stackTrace);
      fail('The translator is not responding. Use a quick phrase instead.');
    }
    ByteData? speech;
    try {
      speech = await gnani.speak(translated, target);
    } catch (error, stackTrace) {
      // The phone can still show and speak the text itself.
      _warn(session, 'Speech failed', error, stackTrace);
    }
    return VoiceClip(
      text: translated,
      language: target,
      heard: text,
      heardLanguage: source,
      audio: speech,
    );
  }

  void _warn(Session session, String what, Object error, StackTrace trace) =>
      session.log(
        what,
        level: LogLevel.warning,
        exception: error,
        stackTrace: trace,
      );
}
