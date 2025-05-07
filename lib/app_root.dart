import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:filmmate/screens/script_input_screen.dart';
import 'package:filmmate/screens/splash_screen.dart';

final _initCompleteProvider = StateProvider<bool>((ref) => false);

class AppRoot extends ConsumerWidget {
  const AppRoot({super.key});

  Future<void> _initializeApp(WidgetRef ref) async {
    // Fake initialization delay
    await Future.delayed(const Duration(seconds: 2));
    ref.read(_initCompleteProvider.notifier).state = true;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initialized = ref.watch(_initCompleteProvider);

    // Trigger initialization only once
    if (!initialized) {
      _initializeApp(ref);
      return SplashScreen(); // Shown only on cold start
    }

    return const ScriptInputScreen(); // Your main screen
  }
}
