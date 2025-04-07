import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voice_notes_ai/screens/settings_screen.dart';
import '../providers/auth_provider.dart';
import '../providers/speech_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _spokenText = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  Future<void> _checkAuthentication() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token'); // Change key name if needed

    if (token == null || token.isEmpty) {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }

  void _startListening() {
    ref.read(speechToTextServiceProvider).startListening((result) {
      setState(() => _spokenText = result);

      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 1500), () {
        ref.read(aiResponseProvider.notifier).getAiResponse(result);
      });
    });
  }

  void _stopListening() {
    ref.read(speechToTextServiceProvider).stopListening();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aiResponse = ref.watch(aiResponseProvider);

    return Scaffold(
      appBar: AppBar(
          title: const Text("Voice Notes AI"),
          actions: [
            IconButton(
              icon: Icon(Icons.settings),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await ref.read(authControllerProvider).logout();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                );
              },
            )
          ]
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text("🎤 You said:", style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(_spokenText.isEmpty ? "Tap mic and speak" : _spokenText),

            const SizedBox(height: 24),
            Text("🤖 AI Response:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            aiResponse.when(
              data: (value) {
                // Read out loud
                Future.microtask(() {
                  ref.read(textToSpeechServiceProvider).speak(value, ref);
                });
                return Text(value);
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text("Error: $err"),
            ),

            const Spacer(),
            FloatingActionButton.extended(
              onPressed: () {
                final isListening = ref.read(speechToTextServiceProvider).isListening;
                isListening ? _stopListening() : _startListening();
              },
              icon: Icon(ref.read(speechToTextServiceProvider).isListening ? Icons.stop : Icons.mic),
              label: Text(ref.read(speechToTextServiceProvider).isListening ? 'Stop' : 'Start'),
            )
          ],
        ),
      ),
    );
  }
}
