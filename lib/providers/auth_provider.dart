import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/auth_state.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../utils/email_mobile_validator.dart';
import 'package:shared_preferences/shared_preferences.dart';

final authServiceProvider = Provider((ref) => AuthService());

final userProvider = StateProvider<User?>((ref) => null);

final isLoadingProvider = StateProvider<bool>((ref)=>false);

final isLoggedInProvider = Provider<bool>((ref) {
  final user = ref.watch(userProvider);
  return user?.token != null;
});

final authTokenProvider = Provider<String?>((ref) {
  final user = ref.watch(userProvider);
  return user?.token;
});

final authControllerProvider = Provider((ref) {
  final authService = ref.read(authServiceProvider);
  return AuthController(ref, authService);
});

final authStateProvider =
StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.read(authServiceProvider);
  return AuthNotifier(ref, authService);
});

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref ref;
  final AuthService _authService;

  AuthNotifier(this.ref, this._authService) : super(AuthInitial());

  Future<void> login(String username, String password) async {
    state = AuthLoading();
    try {
      final userMap = await _authService.login(
        processUsername(username),
        password,
      );

      if (userMap is Map<String, dynamic>) {
        final user = User.fromJson(userMap);
        ref.read(userProvider.notifier).state = user;
        await saveUserToLocal(user);
        state = AuthSuccess(user);
      } else {
        state = AuthFailure("Invalid response format");
      }
    } catch (e) {
      state = AuthFailure("Login failed: ${e.toString()}");
    }
  }

  Future<void> saveUserToLocal(User user) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('token', user.token);
    prefs.setString('name', user.name);
    prefs.setString('email', user.email);
    prefs.setString('mobile', user.mobile);
    prefs.setString('id', user.id);
  }

// Optionally, you can expose logout and signup here too
}

class AuthController {
  final Ref ref;
  final AuthService _authService;

  AuthController(this.ref, this._authService);

  Future<User?> login(String username, String password) async {

    final user = await _authService.login(processUsername(username), password);

    // Ensure the response is a Map<String, dynamic> before passing it to User.fromJson
    if (user is Map<String, dynamic>) {
      User newUser = User.fromJson(user);
      ref.read(userProvider.notifier).state = newUser;
      saveUserToLocal(newUser);
      return newUser;
    } else {
      // Handle the case where the response isn't the expected map
      // You can show an error message or handle as needed
      print("Error: Login response is not a Map<String, dynamic>");
      return null;
    }
  }

  Future<User?> signup(String name, String email, String mobile, String password) async {
    final user = await _authService.signup(name, email, mobile, password);
    ref.read(userProvider.notifier).state = user;
    return user;
  }

  Future<void> logout() async {
    await _authService.logout();
    ref.read(userProvider.notifier).state = null;
  }

  Future<void> saveUserToLocal(User user) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('token', user.token); // Change key name if needed
    prefs.setString('name', user.name); // Change key name if needed
    prefs.setString('email', user.email); // Change key name if needed
    prefs.setString('mobile', user.mobile); // Change key name if needed
    prefs.setString('id', user.id);
  }

  Future<void> loadUserFromLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final name = prefs.getString('name');
    final email = prefs.getString('email');
    final mobile = prefs.getString('mobile');
    final id = prefs.getString('id');

    if(token == null){
      return;
    }

    ref.read(userProvider.notifier).state = User.fromJson({
      "token": token,
      "n": name,
      "e": email,
      "m": mobile,
      "id": id
    });
  }
}
