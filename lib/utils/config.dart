// Change this value to switch environments
const String environment = 'dev';

Map<String, String> apiBaseUrls = {
  'dev': 'http://192.168.1.10:1337',
  'mob': 'http://192.168.82.1:1337',
  'aditya': 'http://192.168.0.105:1337',
  'staging':'https://goodact-staging.onrender.com',
  'prod': 'https://goodact.onrender.com'
};

Map<String, String> videoDownloaderBaseUrlMap = {
  'dev': 'http://192.168.1.10:5000/api',
  'mob': 'http://192.168.82.1:5000/api',
  'aditya': 'http://192.168.0.105:5000/api',
  'staging': 'https://web-production-aec49.up.railway.app/api',
  'prod': 'https://web-production-aec49.up.railway.app/api'
};

Map<String, String> bannerAdIdMap = {
  'dev': 'ca-app-pub-3940256099942544/6300978111',
  'mob': 'ca-app-pub-3940256099942544/6300978111',
  'aditya': 'ca-app-pub-3940256099942544/6300978111',
  'staging': 'ca-app-pub-3940256099942544/6300978111',
  'prod': 'ca-app-pub-9450467951354268/6060661211'
};

Map<String, String> interstitialAdIdMap = {
  'dev': 'ca-app-pub-3940256099942544/1033173712',
  'mob': 'ca-app-pub-3940256099942544/1033173712',
  'aditya': 'ca-app-pub-3940256099942544/1033173712',
  'staging': 'ca-app-pub-3940256099942544/1033173712',
  'prod': 'ca-app-pub-3940256099942544/1033173712'
};

Map<String, String> rewardedAdIdMap = {
  'dev': 'ca-app-pub-3940256099942544/5224354917',
  'mob': 'ca-app-pub-3940256099942544/5224354917',
  'aditya': 'ca-app-pub-3940256099942544/5224354917',
  'staging': 'ca-app-pub-3940256099942544/5224354917',
  'prod': 'ca-app-pub-3940256099942544/5224354917'
};

String get bannerAdId => bannerAdIdMap[environment]!;
String get interstitialAdId => interstitialAdIdMap[environment]!;
String get rewardedAdId => rewardedAdIdMap[environment]!;

Duration get interstitialAdCoolingTime => const Duration(minutes: 10);

String get appName => "FilmMate";

String get vidDownLoaderBaseUrl => videoDownloaderBaseUrlMap[environment]!;

String get baseUrl => apiBaseUrls[environment]!;

String get epContentGenerationUrl => "$baseUrl/ai/generateContent";
String get epReelsScriptGenerationUrl => "$baseUrl/youtube/generateScript";
String get epReelsGetScriptsUrl => "$baseUrl/youtube/getScripts?offset={offset}&limit={limit}";

String get epSignUpUrl => "$baseUrl/UserLogin";
String get epLoginUrl => "$baseUrl/UserLogin/login";