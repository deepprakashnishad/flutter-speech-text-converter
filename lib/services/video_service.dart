import 'dart:convert';
import 'package:http/http.dart' as http;

import '../utils/config.dart';

class VideoService {

  Future<Map<String, dynamic>> getVideoInfo(String url) async {
    try{
      Uri mUrl = Uri.parse('$vidDownLoaderBaseUrl/info?url=$url');
      final response = await http.get(mUrl);
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        Map<String, dynamic> error = json.decode(response.body);
        throw Exception(error['error']);
      }
    }catch(e){
      throw Exception(e);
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