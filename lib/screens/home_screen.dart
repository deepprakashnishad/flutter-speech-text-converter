import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voice_notes_ai/screens/script_input_screen.dart';
import 'package:voice_notes_ai/screens/settings_screen.dart';
import '../providers/auth_provider.dart';
import '../providers/speech_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:getwidget/getwidget.dart';
import 'package:google_fonts/google_fonts.dart';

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
    // _checkAuthentication();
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

  @override
  Widget build(BuildContext context) {
    final aiResponse = ref.watch(aiResponseProvider);

    return Scaffold(
      appBar: GFAppBar(
          title: const Text("Voice Notes AI"),
          backgroundColor: GFColors.PRIMARY,
          actions: [
            IconButton(
              icon: Icon(Icons.youtube_searched_for_outlined, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ScriptInputScreen()),
                );
              },
            ),
            IconButton(
              icon: Icon(Icons.settings, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white,),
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  GFCard(
                    boxFit: BoxFit.cover,
                    title: GFListTile(
                      avatar: const GFAvatar(
                        backgroundImage: AssetImage('assets/images/mic.png'), // Optional image
                      ),
                      title: Text("Start Speaking", style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
                      subTitleText: 'Tap the button below to convert speech to AI-powered content',
                    ),
                    content: Column(
                      children: [
                        const SizedBox(height: 16),
                        GFButton(
                          onPressed: () {
                            final isListening = ref.read(speechToTextServiceProvider).isListening;
                            isListening ? _stopListening() : _startListening();
                          },
                          text: "Start Recording",
                          color: GFColors.SUCCESS,
                          size: GFSize.LARGE,
                          fullWidthButton: true,
                          icon: const Icon(Icons.mic, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  /*GFButton(
                    onPressed: () {
                      // TODO: Navigate to saved notes
                    },
                    text: "My Notes",
                    type: GFButtonType.outline,
                    color: GFColors.PRIMARY,
                    fullWidthButton: true,
                    icon: const Icon(Icons.note),
                  ),*/
/*
            Text("🎤 You said:", style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(_spokenText.isEmpty ? "Tap mic and speak" : _spokenText),

            const SizedBox(height: 24),
            Text("🤖 AI Response:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
*/

                  aiResponse.when(
                    data: (value) {
                      Future.microtask(() {
                        ref.read(textToSpeechServiceProvider).speak(value, ref);
                      });

                      return GFCard(
                        title: GFListTile(
                          avatar: const Icon(Icons.smart_toy, color: GFColors.PRIMARY),
                          title: Text("AI Response", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
                          subTitleText: 'Here’s what the AI generated based on your voice input',
                        ),
                        content: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: GFColors.LIGHT,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: SingleChildScrollView(
                            child: Text(
                              value,
                              style: GoogleFonts.poppins(fontSize: 16),
                            ),
                          ),
                        ),
                      );
                    },
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: CircularProgressIndicator(),
                    ),
                    error: (err, _) => Text("❌ Error: $err", style: const TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ),],
          ),
        )
      )
    );
  }
}
