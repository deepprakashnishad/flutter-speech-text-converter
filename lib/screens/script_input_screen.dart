import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:getwidget/getwidget.dart';
import 'package:voice_notes_ai/screens/my_scripts_screen.dart';

import '../providers/auth_provider.dart';
import '../providers/script_provider.dart';
import 'login_screen.dart';

final List<Map<String, String>> toneOptions = [
  {"emoji": "😂", "name": "Funny"},
  {"emoji": "❤️", "name": "Romantic"},
  {"emoji": "😱", "name": "Suspense"},
  {"emoji": "🎯", "name": "Motivational"},
  {"emoji": "🎭", "name": "Dramatic"},
  {"emoji": "😢", "name": "Emotional"},
  {"emoji": "🔥", "name": "Bold"},
  {"emoji": "🤯", "name": "Mind-blowing"},
];

class ScriptInputScreen extends ConsumerStatefulWidget {
  const ScriptInputScreen({super.key});

  @override
  ConsumerState<ScriptInputScreen> createState() => _ScriptInputScreenState();
}

class _ScriptInputScreenState extends ConsumerState<ScriptInputScreen> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  final TextEditingController _ideaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) {
            setState(() {
              _ideaController.text = val.recognizedWords;
            });
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tone = ref.watch(selectedToneProvider);
    final token = ref.watch(authTokenProvider);
    if (token == null) {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("ScriptDrop 🎬", style: GoogleFonts.poppins(fontSize: 20)),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: Icon(Icons.list_alt_sharp, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyScriptsScreen()),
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text("🎙️ What's your video about?",
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w500)
            ),
            const SizedBox(height: 12),

            /// 👇 Text field with mic button
            Stack(
              alignment: Alignment.centerRight,
              children: [
                GFTextField(
                  controller: _ideaController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: "E.g., When your friend ignores your texts but is active online"
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _isListening ? Icons.mic : Icons.mic_none,
                    color: _isListening ? Colors.red : Colors.grey,
                  ),
                  onPressed: _listen,
                ),
              ],
            ),

            const SizedBox(height: 20),
            Text("🎭 Choose a tone:",
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w500)
            ),
            const SizedBox(height: 8),
            GFDropdown<String>(
              value: tone,
              onChanged: (value) => ref.read(selectedToneProvider.notifier).state = value!,
              items: toneOptions.map((t) {
                return DropdownMenuItem(
                  value: t["name"],
                  child: Text("${t['emoji']} ${t['name']}", style: GoogleFonts.poppins()),
                );
              }).toList(),
              dropdownButtonColor: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            const Spacer(),
            GFButton(
              onPressed: () async {
                final idea = _ideaController.text.trim();
                if (idea.isEmpty) {
                  final snackBar = SnackBar(
                    elevation: 0,
                    backgroundColor: Colors.transparent,
                    content: AwesomeSnackbarContent(
                      title: 'Oops!',
                      message: 'Please enter your video idea',
                      contentType: ContentType.failure,
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(snackBar);
                  return;
                }

                await ref.read(scriptProvider.notifier).generateScript(idea, tone, context);
              },
              text: "Generate Script",
              color: Colors.deepPurple,
              fullWidthButton: true,
              size: GFSize.LARGE,
              shape: GFButtonShape.pills,
            )
          ],
        ),
      ),
    );
  }
}
