import 'package:flutter_riverpod/flutter_riverpod.dart';

class SpeechState {
  final bool isListening;
  final String spokenText;
  final String aiResult;

  SpeechState({
    this.isListening = false,
    this.spokenText = '',
    this.aiResult = '',
  });

  SpeechState copyWith({
    bool? isListening,
    String? spokenText,
    String? aiResult,
  }) {
    return SpeechState(
      isListening: isListening ?? this.isListening,
      spokenText: spokenText ?? this.spokenText,
      aiResult: aiResult ?? this.aiResult,
    );
  }
}