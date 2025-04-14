import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TTSSettings {
  final double pitch;
  final double rate;
  final double volume;
  final String language; // 🌍
  final Map<String, String> voice;

  TTSSettings({
    required this.pitch,
    required this.rate,
    required this.volume,
    required this.language,
    required this.voice
  });

  TTSSettings copyWith({
    double? pitch,
    double? rate,
    double? volume,
    String? language,
    Map<String, String>? voice
  }) {
    return TTSSettings(
      pitch: pitch ?? this.pitch,
      rate: rate ?? this.rate,
      volume: volume ?? this.volume,
      language: language ?? this.language,
      voice: this.voice
    );
  }

  Map<String, dynamic> toMap() => {
    'volume': volume,
    'language': language,
    'rate': rate,
    'pitch': pitch,
    'voice': voice
  };

  factory TTSSettings.fromMap(Map<String, dynamic> map) {
    return TTSSettings(
      pitch: map['pitch'] ?? 1.0,
      rate: map['rate'] ?? 0.5,
      volume: map['volume'] ?? 1.0,
      language: map['language'] ?? 'en-US',
      voice: map['voice']
    );
  }
}

class TTSSettingsNotifier extends StateNotifier<TTSSettings> {
  TTSSettingsNotifier()
      : super(TTSSettings(pitch: 1.0, rate: 1.0, volume: 1.0, language: "en-IN", voice: {"name": "en-in-x-enc-local", "locale": "en-IN"})){
    loadSettings();
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final pitch = prefs.getDouble('tts_pitch') ?? 1.0;
    final rate = prefs.getDouble('tts_rate') ?? 0.5;
    final volume = prefs.getDouble('tts_volume') ?? 1.0;
    final language = prefs.getString('tts_language') ?? 'en-US';
    final jsonVoiceStr = prefs.getString('voice');
    var voice;
    if(jsonVoiceStr != null){
      voice = jsonDecode(jsonVoiceStr);
    }else{
      voice = {"name": "en-in-x-enc-local", "locale": "en-IN"};
    }

    state = TTSSettings(pitch: pitch, rate: rate, volume: volume, language: language, voice: voice);
  }

  Future<void> saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('tts_rate', state.rate);
    await prefs.setDouble('tts_pitch', state.pitch);
    await prefs.setDouble('tts_volume', state.volume);
    await prefs.setString('tts_language', state.language);
    await prefs.setString('tts_voice', jsonEncode(state.voice));
  }

  void setPitch(double value) => state = state.copyWith(pitch: value);
  void setRate(double value) => state = state.copyWith(rate: value);
  void setVolume(double value) => state = state.copyWith(volume: value);
  void setLanguage(String language) {state = state.copyWith(language: language);}
  void setVoice(Map<String, String> voice) {state = state.copyWith(voice: voice);}
}

final ttsSettingsProvider = StateNotifierProvider<TTSSettingsNotifier, TTSSettings>(
      (ref) => TTSSettingsNotifier(),
);

// Define the state for available languages
final availableLanguagesProvider = FutureProvider<List<String>>((ref) async {
  /*FlutterTts flutterTts = FlutterTts();
  List<dynamic> languages = await flutterTts.getLanguages;
  languages.map((language) => language.toString()).toList();*/
  return [ 'hi-IN', 'en-IN', 'en-US', 'en-GB'];
});

final selectedVoiceProvider = StateProvider<Map<String, dynamic>?>((ref) {
  return null;
});

// Define the state for available languages
final availableVoicesProvider = FutureProvider<List<Object?>>((ref) async {
  FlutterTts flutterTts = FlutterTts();
  List<Object?> voices = await flutterTts.getVoices;
  voices = voices
      .whereType<Map<Object?, Object?>>() // Ensure we're working with Maps
      .map((voiceMap) => voiceMap.cast<String, dynamic>()) // Convert to Map<String, dynamic>
      .where((voice) {
    final name = voice['name']?.toString().toLowerCase();    
    final locale = voice['locale']?.toString().toLowerCase();
    final isHighQuality = voice['quality']?.toString() == 'high';
    final isOffline = voice['network_required'] == false || voice['feature'] == 'embedded';
    final isIndian = locale == 'en-in' || locale == 'hi-in'; // Indian English or Hindi
    return isHighQuality && isIndian;
  })
      .toList();
  return voices;
});