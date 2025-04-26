// Change this value to switch environments
const String environment = 'staging';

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

String get appName => "FilmMate";

String get vidDownLoaderBaseUrl => videoDownloaderBaseUrlMap[environment]!;

String get baseUrl => apiBaseUrls[environment]!;

String get epContentGenerationUrl => "$baseUrl/ai/generateContent";
String get epReelsScriptGenerationUrl => "$baseUrl/youtube/generateScript";
String get epReelsGetScriptsUrl => "$baseUrl/youtube/getScripts?offset={offset}&limit={limit}";

String get epSignUpUrl => "$baseUrl/UserLogin";
String get epLoginUrl => "$baseUrl/UserLogin/login";