import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voice_notes_ai/screens/home_screen.dart';
import 'package:voice_notes_ai/screens/script_input_screen.dart';
import 'package:voice_notes_ai/screens/sign_up_screen.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import '../providers/auth_provider.dart';
import '../utils/snackbar_helper.dart';
import 'package:getwidget/getwidget.dart';

final usernameProvider = StateProvider<String>((ref) => '');
final passwordProvider = StateProvider<String>((ref) => '');

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _isNavigating = false;

  @override
  Widget build(BuildContext context) {
    final username = ref.watch(usernameProvider);
    final password = ref.watch(passwordProvider);
    final authController = ref.read(authControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: GFCard(
        boxFit: BoxFit.contain,
        content: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                decoration: const InputDecoration(labelText: 'Username'),
                onChanged: (val) => ref.read(usernameProvider.notifier).state = val,
              ),
              const SizedBox(height: 20),
              TextField(
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                onChanged: (val) => ref.read(passwordProvider.notifier).state = val,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (_isNavigating) return;
                  final user = await authController.login(username, password);

                  if (!mounted) return;

                  if (user != null) {
                    showAwesomeSnackBar(
                      context,
                      'Welcome aboard, ${user.name}!',
                      title: 'Login Successful',
                      contentType: ContentType.success,
                    );

                    _isNavigating = true;

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const ScriptInputScreen()),
                      );
                    });
                  } else {
                    showAwesomeSnackBar(
                      context,
                      'Please check your details and try again.',
                      title: 'Login Failed',
                      contentType: ContentType.failure,
                    );
                  }
                },
                child: const Text('Login'),
              ),
              TextButton(
                onPressed: () {
                  if (_isNavigating) return;

                  _isNavigating = true;

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SignUpScreen()),
                    ).then((_) {
                      _isNavigating = false; // reset navigation state
                    });
                  });
                },
                child: const Text("New User? Sign Up"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
