import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getwidget/getwidget.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voice_notes_ai/providers/auth_provider.dart';
import 'package:voice_notes_ai/screens/login_screen.dart';
import 'package:voice_notes_ai/screens/script_input_screen.dart';
import 'package:voice_notes_ai/screens/splash_screen.dart';
import 'package:voice_notes_ai/theme.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  // Preserve splash screen
  // FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Create container and load user
  final container = ProviderContainer();
  final authController = container.read(authControllerProvider);
  await authController.loadUserFromLocal(); // Load the user data if it exists

  // Pass container to ProviderScope
  runApp(ProviderScope(
    parent: container,
    child: const VoiceNotesAIApp(),
  ));

}

class VoiceNotesAIApp extends ConsumerWidget {
  const VoiceNotesAIApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    return MaterialApp(
      title: 'Voice Notes AI',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      // Navigate to HomeScreen if user is logged in, else navigate to LoginScreen
      home: SplashScreen(),
    );
  }
}

final usernameProvider = StateProvider<String>((ref) => '');
final passwordProvider = StateProvider<String>((ref) => '');

/*class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final username = ref.watch(usernameProvider);
    final password = ref.watch(passwordProvider);
    final authController = ref.read(authControllerProvider);
    final isLoading = ref.watch(isLoadingProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Username'),
              onChanged: (val) => ref.read(usernameProvider.notifier).state = val,
            ),
            TextField(
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              onChanged: (val) => ref.read(passwordProvider.notifier).state = val,
            ),
            const SizedBox(height: 20),
            isLoading?const CircularProgressIndicator():
            ElevatedButton(
              onPressed: () async {
                if(username=="" || password == ""){
                  showAwesomeSnackBar(
                    context,
                    'Username or password is invalid',
                    title: 'Login Failed',
                    contentType: ContentType.failure,
                  );
                  return;
                }
                final user = await authController.login(username, password);
                if (user != null) {
                  showAwesomeSnackBar(
                    context,
                    'Welcome aboard, ${user.name}!',
                    title: 'Login Successful',
                    contentType: ContentType.success,
                  );
                  // Login successful
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                } else {
                  // Login failed
                  showAwesomeSnackBar(
                    context,
                    'Username or password is correct',
                    title: 'Login Failed',
                    contentType: ContentType.failure,
                  );
                }
              },
              child: const Text('Login'),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SignUpScreen()),
                );
              },
              child: const Text("New User? Sign Up"),
            )
          ],
        ),
      ),
    );
  }
}*/

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: const Center(child: Text('You made it!')),
    );
  }
}
/*
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: WidgetsBinding.instance);

  runApp(const ProviderScope(child: VoiceNotesAIApp()));
}

class VoiceNotesAIApp extends ConsumerStatefulWidget {
  const VoiceNotesAIApp({super.key});

  @override
  ConsumerState<VoiceNotesAIApp> createState() => _VoiceNotesAIAppState();
}

class _VoiceNotesAIAppState extends ConsumerState<VoiceNotesAIApp> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initAuth();
  }

  Future<void> _initAuth() async {
    await ref.read(authControllerProvider).loadUserFromLocal();
    FlutterNativeSplash.remove();
    setState(() {
      _initialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) return const SizedBox(); // or splash placeholder
    return MaterialApp(
      title: 'Voice Notes AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: GFColors.PRIMARY),
        useMaterial3: true,
        scaffoldBackgroundColor: GFColors.LIGHT,
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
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
      home: const SplashScreen(), // or conditional screen based on auth
    );
  }
}
*/
