import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:voice_notes_ai/utils/config.dart';

/*final aiResponseProvider = StateNotifierProvider<AiResponseNotifier, AsyncValue<String>>((ref) {
  return AiResponseNotifier();
});*/

final aiResponseProvider = StateNotifierProvider<AiResponseNotifier, AsyncValue<String>>((ref) {
  return AiResponseNotifier();
});

class AiResponseNotifier extends StateNotifier<AsyncValue<String>> {
  AiResponseNotifier() : super(const AsyncValue.data(''));

  Future<void> getAiResponse(String inputText) async {
    state = const AsyncValue.loading();
    try {
      final response = await http.post(
        Uri.parse(epContentGenerationUrl), // Update this
        body: {'prompt': inputText},
      );

      if (response.statusCode == 200) {
        state = AsyncValue.data(response.body);
      } else {
        state = AsyncValue.error('Error from AI service', StackTrace.current);
      }
    } catch (e, st) {
      state = AsyncValue.error(e.toString(), st);
    }
  }
}
