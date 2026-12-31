import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Speaks the companion's short Persian reactions when a voice is available.
/// Bundled sounds cover devices without a Persian speech engine.
class FeedbackVoice {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer();
  int _generation = 0;

  Future<void> play(bool happy) async {
    final generation = ++_generation;
    try {
      await _player.stop();
      await _tts.stop();
      final languages = await _tts.getLanguages;
      final language = (languages as List<dynamic>)
          .whereType<String>()
          .where(
            (locale) =>
                locale.toLowerCase().split(RegExp('[-_]')).first == 'fa',
          )
          .firstOrNull;
      if (generation != _generation) return;
      if (language != null) {
        await _tts.setLanguage(language);
        await _tts.setSpeechRate(0.45);
        await _tts.setVolume(0.7);
        if (generation != _generation) return;
        final result = await _tts.speak(happy ? 'آفرین!' : 'اشکال ندارد');
        if (result == 1 || generation != _generation) return;
      }
    } catch (_) {
      // Speech engines may be unavailable on a device or browser.
    }
    if (generation != _generation) return;
    try {
      await _player.play(
        AssetSource('feedback/${happy ? 'happy' : 'sad'}.wav'),
        volume: 0.55,
      );
    } catch (_) {
      // Feedback remains visible even when audio playback is unavailable.
    }
  }

  Future<void> stop() async {
    _generation++;
    try {
      await _tts.stop();
    } catch (_) {}
    try {
      await _player.stop();
    } catch (_) {}
  }

  Future<void> dispose() async {
    await stop();
    try {
      await _player.dispose();
    } catch (_) {}
  }
}
