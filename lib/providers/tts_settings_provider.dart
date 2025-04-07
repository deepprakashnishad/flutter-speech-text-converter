import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TTSSettings {
  final double pitch;
  final double rate;
  final double volume;
  final String language; // 🌍

  TTSSettings({
    required this.pitch,
    required this.rate,
    required this.volume,
    required this.language,
  });

  TTSSettings copyWith({
    double? pitch,
    double? rate,
    double? volume,
    String? language,
  }) {
    return TTSSettings(
      pitch: pitch ?? this.pitch,
      rate: rate ?? this.rate,
      volume: volume ?? this.volume,
      language: language ?? this.language,
    );
  }

  Map<String, dynamic> toMap() => {
    'volume': volume,
    'language': language,
    'rate': rate,
    'pitch': pitch
  };

  factory TTSSettings.fromMap(Map<String, dynamic> map) {
    return TTSSettings(
      pitch: map['pitch'] ?? 1.0,
      rate: map['rate'] ?? 0.5,
      volume: map['volume'] ?? 1.0,
      language: map['language'] ?? 'en-US',
    );
  }
}

class TTSSettingsNotifier extends StateNotifier<TTSSettings> {
  TTSSettingsNotifier()
      : super(TTSSettings(pitch: 1.0, rate: 1.0, volume: 1.0, language: "en-US")){
    loadSettings();
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final pitch = prefs.getDouble('tts_pitch') ?? 1.0;
    final rate = prefs.getDouble('tts_rate') ?? 0.5;
    final volume = prefs.getDouble('tts_volume') ?? 1.0;
    final language = prefs.getString('tts_language') ?? 'en-US';

    state = TTSSettings(pitch: pitch, rate: rate, volume: volume, language: language);
  }

  Future<void> saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('tts_rate', state.rate);
    await prefs.setDouble('tts_pitch', state.pitch);
    await prefs.setDouble('tts_volume', state.volume);
    await prefs.setString('tts_language', state.language);
  }

  void setPitch(double value) => state = state.copyWith(pitch: value);
  void setRate(double value) => state = state.copyWith(rate: value);
  void setVolume(double value) => state = state.copyWith(volume: value);
  void setLanguage(String language) {state = state.copyWith(language: language);}
}

final ttsSettingsProvider = StateNotifierProvider<TTSSettingsNotifier, TTSSettings>(
      (ref) => TTSSettingsNotifier(),
);