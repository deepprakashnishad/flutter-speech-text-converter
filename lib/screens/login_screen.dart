import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voice_notes_ai/screens/home_screen.dart';
import 'package:voice_notes_ai/screens/sign_up_screen.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import '../providers/auth_provider.dart';
import '../utils/snackbar_helper.dart';
import 'package:getwidget/getwidget.dart';
import 'package:google_fonts/google_fonts.dart';

final usernameProvider = StateProvider<String>((ref) => '');
final passwordProvider = StateProvider<String>((ref) => '');

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              TextField(
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                onChanged: (val) => ref.read(passwordProvider.notifier).state = val,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  final user = await authController.login(username, password);
                  if (user != null) {
                    // Navigate to home or store in provider
                    showAwesomeSnackBar(
                      context, 'Welcome aboard, ${user.name}!',
                      title: 'Login Successful',
                      contentType: ContentType.success,
                    );
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                    );
                    WidgetsBinding.instance.addPostFrameCallback((_){

                    });
                  } else {
                    showAwesomeSnackBar(
                      context, 'Please check your details and try again.',
                      title: 'Signup Failed',
                      contentType: ContentType.failure,
                    );
                  }
                },
                child: const Text('Login'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const SignUpScreen()),
                  );
                },
                child: const Text("Existing User? Login"),
              ),
            ],
          ),
        ),
      )
    );
  }
}
