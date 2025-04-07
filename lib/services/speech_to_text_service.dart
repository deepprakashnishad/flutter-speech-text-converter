import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../state/ai_provider.dart';

class SpeechToTextService {
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _isListening = false;
  bool get isListening => _isListening;
  Timer? _debounceTimer;

  Future<bool> initialize() async {
    return await _speech.initialize();
  }

  void startListening(Function(String) onResult) async{
    _isListening = true;
    bool available = await _speech.initialize(
      onStatus: (status) => print('Status: $status'),
      onError: (error) => print('Error: $error'),
    );
    if (available) {
      _speech.listen(
        onResult: (result) => onResult(result.recognizedWords),
      );
    } else {
      throw Exception("Speech recognition not available");
    }
  }

  void onSpeechResult(String result, WidgetRef ref) {
    // Cancel previous timer if speech is ongoing
    _debounceTimer?.cancel();

    // Start a new debounce timer
    _debounceTimer = Timer(Duration(seconds: 2), () {
      if (result.trim().isNotEmpty) {
        // Now trigger AI response after 2 seconds of silence
        ref.read(aiResponseProvider.notifier).getAiResponse(result);
      }
    });
  }

  void stopListening() {
    _isListening = false;
    _speech.stop();
  }
}
