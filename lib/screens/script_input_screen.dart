import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:filmmate/screens/script_list_screen.dart';
import 'package:filmmate/screens/video_downloader_screen.dart';
import 'package:filmmate/utils/config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:getwidget/getwidget.dart';
import '../providers/auth_provider.dart';
import '../providers/script_provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../utils/ad_throttle_manager.dart';
import '../widgets/interstitial_ad_manager.dart';
import 'login_screen.dart';

final List<Map<String, String>> toneOptions = [
  {"emoji": "😂", "name": "Funny"},
  {"emoji": "❤️", "name": "Romantic"},
  {"emoji": "😱", "name": "Suspense"},
  {"emoji": "🎯", "name": "Motivational"},
  {"emoji": "🎭", "name": "Dramatic"},
  {"emoji": "😢", "name": "Emotional"},
  {"emoji": "🔥", "name": "Bold"},
  {"emoji": "🤯", "name": "Mind-blowing"},
];

final List<Map<String, String>> languageOptions = [
  {"value": "hindi", "name": "Hindi"},
  {"value": "english", "name": "English"},
  {"value": "marathi", "name": "Marathi"},
  {"value": "spanish", "name": "Spanish"},
  {"value": "german", "name": "German"},
  {"value": "french", "name": "French"}
];

final List<Map<String, String>> videoLengthOptions = [
  {"value": "30 secs", "name": "30 Seconds"},
  {"value": "45 secs", "name": "45 Seconds"},
  {"value": "60 secs", "name": "1 minute"},
];

class ScriptInputScreen extends ConsumerStatefulWidget {
  const ScriptInputScreen({super.key});

  @override
  ConsumerState<ScriptInputScreen> createState() => _ScriptInputScreenState();
}

class _ScriptInputScreenState extends ConsumerState<ScriptInputScreen> {
  late stt.SpeechToText _speech;
  bool _isListening = false;

  final TextEditingController _ideaController = TextEditingController();

  late BannerAd _bannerAd;
  bool _isBannerAdReady = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _loadBannerAd();
    InterstitialAdManager.loadAd(adUnitId: interstitialAdId);
  }

  @override
  void dispose() {
    _bannerAd.dispose();
    super.dispose();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: bannerAdId,  // Replace with your ad unit ID
      size: AdSize.banner,
      request: AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isBannerAdReady = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          print('Banner ad failed to load: $error');
        },
      ),
    );
    _bannerAd.load();
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) {
            setState(() {
              _ideaController.text = val.recognizedWords;
            });
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tone = ref.watch(selectedToneProvider);
    final language = ref.watch(selectedLanguageProvider);
    final videoLength = ref.watch(selectedVideoLengthProvider);
    bool _isLoading = ref.watch(isLoadingProvider);
    final isLoggedIn = ref.watch(isLoggedInProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text("ScriptDrop 🎬", style: GoogleFonts.poppins(fontSize: 20)),
        actions: [
          IconButton(
            icon: Icon(Icons.cloud_download),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const VideoDownloader()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.list_alt_sharp),
            onPressed: () {
              if(isLoggedIn){
                AdThrottleManager.showInterstitialWithThrottle(onProceed: (){
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ScriptListScreen()),
                  );
                });
              }else{
                AwesomeSnackbarContent(
                  title: 'Sign In Required',
                  message: 'Please login to save the scripts',
                  contentType: ContentType.failure,
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }

            },
          ),
          IconButton(
            icon: isLoggedIn?
              const Icon(Icons.logout):
              const Icon(Icons.login),
            onPressed: () async {
              await ref.read(authControllerProvider).logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => LoginScreen()),
                    (route) => false,
              );
            },
          )
        ]
      ),
      body: SingleChildScrollView(child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            /// 🎙️ Video Idea Input
            Text("🎙️ What's your video about?",
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)
            ),
            const SizedBox(height: 10),

            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    TextField(
                      controller: _ideaController,
                      maxLines: 4,
                      style: GoogleFonts.poppins(),
                      decoration: const InputDecoration(
                        hintText: "E.g., When your friend ignores your texts but is active online",
                        border: InputBorder.none,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        _isListening ? Icons.mic : Icons.mic_none,
                        color: _isListening ? Colors.red : Colors.deepPurpleAccent,
                        size: 28,
                      ),
                      onPressed: _listen,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
            Text("🎭 Choose a tone:",
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w500)
            ),
            const SizedBox(height: 8),
            GFDropdown<String>(
              value: tone,
              onChanged: (value) => ref.read(selectedToneProvider.notifier).state = value!,
              items: toneOptions.map((t) {
                return DropdownMenuItem(
                  value: t["name"],
                  child: Text("${t['emoji']} ${t['name']}", style: GoogleFonts.poppins()),
                );
              }).toList(),

              dropdownButtonColor: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            SizedBox(height: 24,),
            Text("🌐 Language:",
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)
            ),
            GFDropdown<String>(
              value: language,
              onChanged: (value) => ref.read(selectedLanguageProvider.notifier).state = value!,
              items: languageOptions.map((t) {
                return DropdownMenuItem(
                  value: t["value"],
                  child: Text("\ ${t['name']}", style: GoogleFonts.poppins()),
                );
              }).toList(),
              dropdownButtonColor: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            SizedBox(height: 24,),
            /// ⏱️ Video Length
            Text("⏱️ Video Duration:",
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)
            ),
            GFDropdown<String>(
              value: videoLength,
              onChanged: (value) => ref.read(selectedVideoLengthProvider.notifier).state = value!,
              items: videoLengthOptions.map((t) {
                return DropdownMenuItem(
                  value: t["value"],
                  child: Text("${t['name']}", style: GoogleFonts.poppins()),
                );
              }).toList(),
              dropdownButtonColor: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            const SizedBox(height: 24,),
            _isLoading?
            CircularProgressIndicator():
            GFButton(
              onPressed: () async {
                final idea = _ideaController.text.trim();
                if (idea.isEmpty) {
                  AwesomeSnackbarContent(
                    title: 'Oops!',
                    message: 'Please enter your video idea',
                    contentType: ContentType.failure,
                  );
                  return;
                }
                InterstitialAdManager.showAd(
                  onAdDismissed: () async {
                    await ref.read(scriptProvider.notifier).generateScript(
                        idea, tone, language, videoLength, context);
                  },
                  onAdFailedToShow: () async {
                    await ref.read(scriptProvider.notifier).generateScript(
                        idea, tone, language, videoLength, context);
                  },
                );
              },
              text: "Generate Script",
              color: Colors.purple,
              fullWidthButton: true,
              size: GFSize.LARGE,
              shape: GFButtonShape.pills,
              textStyle: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              )
            ),
            if (_isBannerAdReady)
              Container(
                height: 50,
                child: AdWidget(ad: _bannerAd),
              )
          ],
        ),
      )),
    );
  }
}
