import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:voice_notes_ai/models/user.dart';
import 'package:voice_notes_ai/utils/config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  Future<User> signup(String name, String email, String mobile, String password) async {
    final response = await http.post(
      Uri.parse(epSignUpUrl),
      body: {
        'n': name,
        'e': email,
        'm': mobile,
        'password': password,
      },
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    var authUrl = epLoginUrl;
    try{
      final response = await http.post(
        Uri.parse(authUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Save token/user info if needed
        return data is Map<String, dynamic> ? data : {};
      }
    }catch(e){
     print(e);
    }
    return {};
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
}
