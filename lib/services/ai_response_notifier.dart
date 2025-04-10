import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../utils/config.dart';

class AiResponseNotifier extends StateNotifier<AsyncValue<String>> {
  AiResponseNotifier() : super(const AsyncValue.data(""));

  Future<void> getAiResponse(String inputText) async {
    state = const AsyncValue.loading();
    try {
      final response = await http.post(
        Uri.parse(epContentGenerationUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'prompt': inputText}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if(data['success']){
          state = AsyncValue.data(data['result'] ?? 'No content generated.');
        }else{
          state = AsyncValue.data('Failed to get AI response.');
        }
      } else {
        state = AsyncValue.error('Error from AI service', StackTrace.current);
      }
    } catch (e, st) {
      state = AsyncValue.error(e.toString(), st);
    }
  }
}
