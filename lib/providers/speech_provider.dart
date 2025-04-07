import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/speech_to_text_service.dart';
import '../services/text_to_speech_service.dart';
import '../services/ai_response_notifier.dart';

// Service providers
final speechToTextServiceProvider = Provider((ref) => SpeechToTextService());
final textToSpeechServiceProvider = Provider((ref) => TextToSpeechService());

// AI Response state
final aiResponseProvider = StateNotifierProvider<AiResponseNotifier, AsyncValue<String>>(
      (ref) => AiResponseNotifier(),
);
