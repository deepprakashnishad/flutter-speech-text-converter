// services/storage_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageService {
  static const _downloadedVideosKey = 'downloaded_videos';

  Future<void> saveDownloadedVideos(List<Map<String, dynamic>> videos) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _downloadedVideosKey,
      jsonEncode(videos),
    );
  }

  Future<List<Map<String, dynamic>>> getDownloadedVideos() async {
    final prefs = await SharedPreferences.getInstance();
    final videosJson = prefs.getString(_downloadedVideosKey);
    if (videosJson == null) return [];

    try {
      final List<dynamic> videosList = jsonDecode(videosJson);
      return videosList.map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (e) {
      print('Error parsing videos: $e');
      return [];
    }
  }
}