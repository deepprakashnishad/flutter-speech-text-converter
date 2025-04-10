import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:voice_notes_ai/utils/config.dart';

class ScriptApi {
  static Future<Map<String, dynamic>> generate({
    required String idea,
    required String tone,
    required String token
  }) async {

    final response = await http.post(
      Uri.parse(epReelsScriptGenerationUrl), // Replace with your Sails.js endpoint
      headers: {
        "Content-Type": "application/json",
        'Authorization': 'Bearer $token'
      },
      body: json.encode({"idea": idea, "tone": tone}),
    );

    if (response.statusCode == 200) {
      var result = json.decode(response.body);
      return result;
    } else {
      throw Exception("Failed to fetch script");
    }
  }
}
