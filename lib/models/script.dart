// models/script_model.dart
class Script {
  final String id;
  final String personId;
  final String idea;
  final String? tone;
  final List<Map<String, dynamic>> scene;
  final String? title;
  final List<String>? hashtags;
  final String? caption;
  final DateTime createdAt;

  Script({
    required this.id,
    required this.personId,
    required this.idea,
    this.tone,
    required this.scene,
    this.title,
    this.hashtags,
    this.caption,
    required this.createdAt,
  });

  factory Script.fromJson(Map<String, dynamic> json) {
    try {
      return Script(
        id: json['id']?.toString() ?? '', // Handle null and conversion
        personId: json['p']?.toString() ?? '', // 'p' from your model
        idea: json['i']?.toString() ?? '', // Required field
        tone: json['t']?.toString(),
        scene: _parseScriptContent(json['s']), // Handle different possible formats
        title: json['title']?.toString(),
        hashtags: _parseHashtags(json['hashtags']),
        caption: json['caption']?.toString(),
        createdAt: _parseDateTime(json['createdAt']),
      );
    } catch (e, stackTrace) {
      print('Error parsing script JSON: $e\n$stackTrace');
      rethrow;
    }
  }

// Helper methods for parsing
  static List<Map<String, dynamic>> _parseScriptContent(dynamic scriptData) {
    if (scriptData is List) {
      return scriptData.whereType<Map<String, dynamic>>().toList();
    }
    return [];
  }

  static List<Script> parseScripts(dynamic data) {
    try {
      if (data is! List) {
        throw const FormatException('Expected a list of scripts');
      }

      return data.map<Script>((e) {
        if (e is Map<String, dynamic>) {
          return Script.fromJson(e);
        } else {
          throw FormatException('Unexpected script format: ${e.runtimeType}');
        }
      }).toList();
    } catch (e, stackTrace) {
      print('Error parsing scripts: $e\n$stackTrace');
      rethrow;
    }
  }

  static List<String>? _parseHashtags(dynamic hashtags) {
    if (hashtags == null) return null;
    if (hashtags is List) {
      return hashtags.map((e) => e.toString()).toList();
    }
    return [hashtags.toString()];
  }

  static DateTime _parseDateTime(dynamic date) {
    if (date is DateTime) return date;
    if (date is String) return DateTime.parse(date);
    throw FormatException('Invalid date format: $date');
  }
}