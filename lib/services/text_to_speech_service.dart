import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/tts_settings_provider.dart';

class TextToSpeechService {
  final FlutterTts _flutterTts = FlutterTts();

  TextToSpeechService() {
    _initTts();
  }

  void _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setSpeechRate(0.5); // optional: adjust speed
    await _flutterTts.setVoice({"name": "en-in-x-enc-local", "locale": "en-IN"});
  }

  Future<void> speak(String text, WidgetRef ref) async {
    final settings = ref.read(ttsSettingsProvider);
    await _flutterTts.setLanguage(settings.language);
    await _flutterTts.setPitch(settings.pitch);
    await _flutterTts.setSpeechRate(settings.rate);
    await _flutterTts.setVolume(settings.volume);

    await _flutterTts.speak(text);
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }

  Future<void> pause() async {
    await _flutterTts.pause();
  }
}
