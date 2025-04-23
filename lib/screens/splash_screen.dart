import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:voice_notes_ai/screens/script_input_screen.dart';
import 'package:voice_notes_ai/screens/settings_screen.dart';
import 'package:voice_notes_ai/screens/video_downloader_screen.dart';

import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    FlutterNativeSplash.remove();
    _navigateToHome();
  }

  Future<void> _navigateToHome() async {
    await Future.delayed(const Duration(seconds: 3)); // Simulating a delay (e.g. checking token, etc.)
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const VideoDownloader()), // Replace with your home screen
      // MaterialPageRoute(builder: (context) => const ScriptInputScreen()), // Replace with your home screen
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
