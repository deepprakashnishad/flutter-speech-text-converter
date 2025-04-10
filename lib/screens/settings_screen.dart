import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../providers/tts_settings_provider.dart';
import '../services/text_to_speech_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const Map<String, String> demoTextByLang = {
    "en-IN": "This is a preview voice. Voice Notes AI helps you capture ideas instantly, convert speech to text, and generate smart content using AI.",
    "hi-IN": "यह एक पूर्वावलोकन आवाज़ है। Voice Notes AI आपकी बातों को तुरंत पकड़ता है, उन्हें टेक्स्ट में बदलता है और AI की मदद से स्मार्ट कंटेंट बनाता है।",
    "en-GB": "This is a preview voice. Voice Notes AI helps you capture ideas instantly, convert speech to text, and generate smart content using AI.",
    "en-US": "This is a preview voice. Voice Notes AI helps you capture ideas instantly, convert speech to text, and generate smart content using AI."
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(ttsSettingsProvider);
    final notifier = ref.read(ttsSettingsProvider.notifier);
    final availableLanguages = ref.watch(availableLanguagesProvider);
    final availableVoices = ref.watch(availableVoicesProvider);
    final selectedVoice = ref.watch(selectedVoiceProvider);

    var flutterTts = FlutterTts();
    return Scaffold(
      appBar: AppBar(
        title: const Text("TTS Settings"),

      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text("Pitch"),
            Slider(
              min: 0.5,
              max: 2.0,
              value: settings.pitch,
              onChanged: notifier.setPitch,
              label: settings.pitch.toStringAsFixed(2),
            ),
            const Text("Rate"),
            Slider(
              min: 0.5,
              max: 2.0,
              value: settings.rate,
              onChanged: notifier.setRate,
              label: settings.rate.toStringAsFixed(2),
            ),
            const Text("Volume"),
            Slider(
              min: 0.0,
              max: 1.0,
              value: settings.volume,
              onChanged: (value) => notifier.setVolume(value),
              label: settings.volume.toStringAsFixed(2),
            ),
            availableLanguages.when(
              data: (languages) {
                return DropdownButton<String>(
                  value: settings.language,  // Select first language or null
                  items: languages.map((lang) {
                    return DropdownMenuItem<String>(
                      value: lang,
                      child: Text(lang),
                    );
                  }).toList(),
                  onChanged: (newLang) {
                    // Handle language change (e.g., update TTS engine with selected language)
                    print('Selected Language: $newLang');
                    if(newLang != null){
                      flutterTts.setLanguage(newLang);
                      notifier.setLanguage(newLang);
                    }
                  },
                );
              },
              error: (err, stack)=>Text("Failed to load language"),
              loading: ()=>CircularProgressIndicator()
            ),
            availableVoices.when(
              data: (voices) {
                // First, cast the List<Object> to List<dynamic> or List<Map<String, dynamic>>
                // depending on what flutter_tts actually returns
                final voiceList = voices.cast<Map<String, dynamic>>();
                return DropdownButton<Map<String, dynamic>>(
                  value: selectedVoice,
                  hint: Text('Select a voice'),
                  items: voiceList.map((voice) {
                    return DropdownMenuItem<Map<String, dynamic>>(
                      value: voice,
                      // Display the voice name - adjust based on actual structure
                      child: Text(voice['name'] ?? 'Unnamed voice'),
                    );
                  }).toList(),
                  onChanged: (Map<String, dynamic>? selectedVoice) async{
                    if (selectedVoice != null) {
                      // Convert Map<String, dynamic> to Map<String, String>
                      final Map<String, String> voiceParams = {
                        'name': selectedVoice['name']?.toString() ?? '',
                        'locale': selectedVoice['locale']?.toString() ?? '',
                      };
                      await flutterTts.setVoice(voiceParams);
                      await flutterTts.speak("Voice selected");
                      notifier.setVoice(voiceParams);
                      ref.read(selectedVoiceProvider.notifier).state = selectedVoice;
                    }
                  },
                );
              },
              error: (err, stack) => Text("Failed to load voices"),
              loading: () => CircularProgressIndicator(),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () {
                final ttsService = TextToSpeechService();
                ttsService.speak(demoTextByLang[settings.language]!, ref);
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text("Play Demo"),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Settings saved 🎉')));
              },
              child: const Text("Save Settings"),
            )
          ],
        ),
      ),
    );
  }
}
