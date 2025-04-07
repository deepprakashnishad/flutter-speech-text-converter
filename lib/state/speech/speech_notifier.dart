import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voice_notes_ai/services/speech_to_text_service.dart';
import '../../providers/speech_provider.dart'; // assuming you declared speechToTextServiceProvider here

final speechNotifierProvider =
StateNotifierProvider<SpeechNotifier, String>((ref) {
  return SpeechNotifier(ref);
});

class SpeechNotifier extends StateNotifier<String> {
  final Ref ref; // ✅ correct type is Ref

  SpeechNotifier(this.ref) : super('');

  bool _isListening = false;

  bool get isListening => _isListening;

  Future<void> startListening() async {
    _isListening = true;

    final speechToText = ref.read(speechToTextServiceProvider);

    speechToText.startListening((text) {
      state = text;
    });
  }

  void stopListening() {
    _isListening = false;
    ref.read(speechToTextServiceProvider).stopListening();
  }
}
