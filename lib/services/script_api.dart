import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voice_notes_ai/providers/auth_provider.dart';

import 'package:voice_notes_ai/utils/config.dart';
import 'package:voice_notes_ai/utils/snackbar_helper.dart';

import '../models/script.dart';

class ScriptApi {
  static Future<Map<String, dynamic>> generate({
    required String idea,
    required String tone,
    required String language,
    required String videoLength,
    required String? token
  }) async {
    final response = await http.post(
      Uri.parse(epReelsScriptGenerationUrl), // Replace with your Sails.js endpoint
      headers: {
        "Content-Type": "application/json",
        'Authorization': 'Bearer $token'
      },
      body: json.encode({
        "idea": idea,
        "tone": tone,
        "language": language,
        "videoLength": videoLength
      }),
    );

    if (response.statusCode == 200) {
      var result = json.decode(response.body);
      return result;
    } else {
      throw Exception("Failed to fetch script");
    }
  }

  static Future<List<Script>> getScripts({required int limit,
    required int offset, required String token}) async {
    // Replace this with your actual API call
    // Example:
    try{
      String url = epReelsGetScriptsUrl
          .replaceFirst("{offset}", offset.toString())
          .replaceFirst("{limit}", limit.toString());
      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          'Authorization': 'Bearer $token'
        },
      );
      dynamic data = json.decode(response.body);
      final scripts = Script.parseScripts(data);
      return scripts;
    }catch(e){
      print(e);
      return [];
    }
    // Mock implementation for demonstration
    /*await Future.delayed(const Duration(seconds: 1));
    return List.generate(limit, (index) => Script(
      id: '${offset + index}',
      personId: 'user123',
      idea: 'Script idea ${offset + index}',
      tone: index % 2 == 0 ? 'Professional' : 'Casual',
      scene: ['This is paragraph 1 of script ${offset + index}.', 'This is paragraph 2 of script ${offset + index}.'],
      title: 'Script Title ${offset + index}',
      hashtags: ['business', 'marketing', 'ideas'],
      caption: 'Check out this amazing script! #business #marketing',
      createdAt: DateTime.now().subtract(Duration(days: index)),
    ));*/
  }
}
