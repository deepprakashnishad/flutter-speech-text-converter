import 'dart:convert';
import 'package:http/http.dart' as http;

import '../utils/config.dart';

class VideoService {

  Future<Map<String, dynamic>> getVideoInfo(String url) async {
    final response = await http.get(Uri.parse('$vidDownLoaderBaseUrl/info?url=$url'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load video info');
    }
  }

  Future<Map<String, dynamic>> downloadVideo(
      String url, String formatId) async {
    final response = await http.post(
      Uri.parse('$vidDownLoaderBaseUrl/download'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'url': url, 'format_id': formatId}),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to download video');
    }
  }
}