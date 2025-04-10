import 'package:http/http.dart' as http;
import 'package:voice_notes_ai/utils/config.dart';
import 'auth_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState());

  Future<void> login(String email, String password) async {
    state = AuthState(isLoading: true);
    try {
      final response = await http.post(
        Uri.parse(epLoginUrl),
        body: {'email': email, 'password': password},
      );
      if (response.statusCode == 200) {
        // TODO: Store token or move to home screen
        state = AuthState();
      } else {
        state = AuthState(error: 'Login failed');
      }
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }

  Future<void> signup(String email, String password) async {
    state = AuthState(isLoading: true);
    try {
      final response = await http.post(
        Uri.parse(epSignUpUrl),
        body: {'email': email, 'password': password},
      );
      if (response.statusCode == 200) {
        state = AuthState();
      } else {
        state = AuthState(error: 'Signup failed');
      }
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }
}