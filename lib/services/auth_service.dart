import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import '../utils/config.dart';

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
     if (kDebugMode) {
       print(e);
     }
    }
    return {};
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
}
