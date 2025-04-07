import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/config.dart';

class AIService {
  static Future<String> getAIResponse(String inputText) async {
    try {

      final response = await http.post(
        Uri.parse(epContentGeneration),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'prompt': inputText}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if(data['success']){
          return data['result'] ?? 'No content generated.';
        }else{
          return 'Failed to get AI response.';
        }
      } else {
        return 'Failed to get AI response.';
      }
    } catch (e) {
      return 'Error: $e';
    }
  }
}
