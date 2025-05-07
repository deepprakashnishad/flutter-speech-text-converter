import 'package:filmmate/app_root.dart';
import 'package:filmmate/providers/auth_provider.dart';
import 'package:filmmate/screens/splash_screen.dart';
import 'package:filmmate/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();

  // Preserve splash screen
  // FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Create container and load user
  final container = ProviderContainer();
  final authController = container.read(authControllerProvider);
  await authController.loadUserFromLocal(); // Load the user data if it exists

  // Pass container to ProviderScope
  runApp(ProviderScope(
    parent: container,
    child: const FilmMateApp(),
  ));

}

class FilmMateApp extends ConsumerWidget {
  const FilmMateApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Voice Notes AI',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      // Navigate to HomeScreen if user is logged in, else navigate to LoginScreen
      home: SplashScreen(),
      restorationScopeId: 'root',
    );
  }
}

final usernameProvider = StateProvider<String>((ref) => '');
final passwordProvider = StateProvider<String>((ref) => '');

/*
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: const Center(child: Text('You made it!')),
    );
  }
}*/
