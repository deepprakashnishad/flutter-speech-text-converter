import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/tts_settings_provider.dart';
import '../services/text_to_speech_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const Map<String, String> demoTextByLang = {
    "en-US": "This is a preview voice. Voice Notes AI helps you capture ideas instantly, convert speech to text, and generate smart content using AI.",
    "en-GB": "This is a preview voice. Voice Notes AI helps you capture ideas instantly, convert speech to text, and generate smart content using AI.",
    "es-ES": "Esta es una voz de vista previa. Voice Notes AI te ayuda a capturar ideas al instante, convertir voz en texto y generar contenido inteligente con IA.",
    "fr-FR": "Ceci est une voix de prévisualisation. Voice Notes AI vous aide à capturer instantanément vos idées, convertir la voix en texte et générer du contenu intelligent avec l’IA.",
    "de": "Dies ist eine Vorschau-Stimme. Voice Notes AI hilft dir, Ideen sofort festzuhalten, Sprache in Text umzuwandeln und intelligente Inhalte mit KI zu erstellen.",
    "it": "Questa è una voce di anteprima. Voice Notes AI ti aiuta a catturare idee all'istante, convertire la voce in testo e generare contenuti intelligenti con l'AI.",
    "hi-IN": "यह एक पूर्वावलोकन आवाज़ है। Voice Notes AI आपकी बातों को तुरंत पकड़ता है, उन्हें टेक्स्ट में बदलता है और AI की मदद से स्मार्ट कंटेंट बनाता है।",
    "zh": "这是一个预览语音。Voice Notes AI 帮助您即时记录想法，将语音转换为文字，并通过 AI 生成智能内容。",
    "ja": "これはプレビュー音声です。Voice Notes AI はアイデアを即座に記録し、音声をテキストに変換し、AI を使ってスマートなコンテンツを生成します。",
    "ko": "이것은 미리보기 음성입니다. Voice Notes AI는 아이디어를 즉시 기록하고, 음성을 텍스트로 변환하며, AI로 스마트 콘텐츠를 생성합니다.",
    "ru": "Это предварительный голос. Voice Notes AI помогает мгновенно фиксировать идеи, преобразовывать речь в текст и создавать умный контент с помощью ИИ.",
    "ar": "هذا صوت معاينة. يساعدك Voice Notes AI على التقاط الأفكار فورًا، وتحويل الكلام إلى نص، وإنشاء محتوى ذكي باستخدام الذكاء الاصطناعي."
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(ttsSettingsProvider);
    final notifier = ref.read(ttsSettingsProvider.notifier);
    final languages = ['en-US', 'en-GB', 'hi-IN', 'es-ES', 'fr-FR']; // Add more as needed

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
            DropdownButton<String>(
              value: settings.language,
              onChanged: (value) {
                if (value != null) {
                  notifier.setLanguage(value);
                }
              },
              items: languages
                  .map((lang) => DropdownMenuItem(
                value: lang,
                child: Text(lang),
              ))
                  .toList(),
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
