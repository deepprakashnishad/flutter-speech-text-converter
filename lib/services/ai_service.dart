import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/config.dart';

class AIService {
  static Future<String> getAIResponse(String inputText) async {
    try {

      final response = await http.post(
        Uri.parse(epContentGenerationUrl),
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

  static Future<Map<String, dynamic>> generate({
    required String idea,
    required String tone,
  }) async {
    final response = await http.post(
      Uri.parse("http://localhost:1337/api/generate-script"), // Replace with your Sails.js endpoint
      headers: {"Content-Type": "application/json"},
      body: json.encode({"idea": idea, "tone": tone}),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Failed to fetch script");
    }
  }
}
