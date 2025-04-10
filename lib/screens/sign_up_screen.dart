import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import '../providers/auth_provider.dart';
import '../utils/snackbar_helper.dart';
import 'package:getwidget/getwidget.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();

  bool isLoading = false;

  Future<void> _signUp() async {
    setState(() => isLoading = true);

    final authController = ref.read(authControllerProvider);
    final user = await authController.signup(
      _nameController.text,
      _emailController.text,
      _mobileController.text,
      _passwordController.text,
    );

    setState(() => isLoading = false);

    if (user != null) {
      showAwesomeSnackBar(
        context, 'Welcome aboard, ${_nameController.text}!',
        title: 'Signup Successful',
        contentType: ContentType.success,
      );
      Navigator.pop(context); // Navigate back to login or home
    } else {
      showAwesomeSnackBar(
        context, 'Please check your details and try again.',
        title: 'Signup Failed',
        contentType: ContentType.failure,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sign Up")),
      body: GFCard(
        boxFit: BoxFit.contain,
        content: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email')),
              TextField(controller: _mobileController, decoration: const InputDecoration(labelText: 'Mobile')),
              TextField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: isLoading ? null : _signUp,
                child: isLoading ? const CircularProgressIndicator() : const Text('Sign Up'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  );
                },
                child: const Text("Don't have an account? Sign Up"),
              ),
            ],
          ),
        ),
      )
    );
  }
}
