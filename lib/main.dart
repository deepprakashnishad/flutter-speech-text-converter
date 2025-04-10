import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getwidget/getwidget.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voice_notes_ai/providers/auth_provider.dart';
import 'package:voice_notes_ai/screens/splash_screen.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'screens/home_screen.dart';

void main() async{
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  // Preserve splash
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Create container and load user
  final container = ProviderContainer();
  final authController = container.read(authControllerProvider);
  await authController.loadUserFromLocal();

  // Pass container to ProviderScope
  runApp(ProviderScope(
    parent: container,
    child: const VoiceNotesAIApp(),
  ));
}

class VoiceNotesAIApp extends StatelessWidget {
  const VoiceNotesAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voice Notes AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: GFColors.PRIMARY),
        useMaterial3: true,
        scaffoldBackgroundColor: GFColors.LIGHT,
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: GFColors.PRIMARY,
          foregroundColor: Colors.white,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: GFColors.PRIMARY,
            foregroundColor: Colors.white,
            textStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
