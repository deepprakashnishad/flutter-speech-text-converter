// Change this value to switch environments
const String environment = 'dev';

Map<String, String> apiBaseUrls = {
  'dev': 'http://192.168.1.10:1337',
  'mob': 'http://192.168.82.1:1337',
  'prod': 'https://your-prod-domain.com'
};

Map<String, String> videoDownloaderBaseUrlMap = {
  'dev': 'http://192.168.1.10:5000/api',
  'mob': 'http://192.168.82.1:1337',
  'prod': 'https://your-prod-domain.com'
};

String get vidDownLoaderBaseUrl => videoDownloaderBaseUrlMap[environment]!;

String get baseUrl => apiBaseUrls[environment]!;

String get epContentGenerationUrl => "$baseUrl/ai/generateContent";
String get epReelsScriptGenerationUrl => "$baseUrl/youtube/generateScript";
String get epReelsGetScriptsUrl => "$baseUrl/youtube/getScripts?offset={offset}&limit={limit}";

String get epSignUpUrl => "$baseUrl/UserLogin";
String get epLoginUrl => "$baseUrl/UserLogin/login";