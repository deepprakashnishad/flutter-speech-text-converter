// Change this value to switch environments
const String environment = 'dev';

Map<String, String> apiBaseUrls = {
  'dev': 'http://192.168.1.10:1337',
  'prod': 'https://your-prod-domain.com'
};

String get baseUrl => apiBaseUrls[environment]!;

String get epContentGenerationUrl => "$baseUrl/ai/generateContent";
String get epReelsScriptGenerationUrl => "$baseUrl/youtube/generateScript";
String get epReelsGetScriptsUrl => "$baseUrl/youtube/getScripts?page={page}&limit={limit}";

String get epSignUpUrl => "$baseUrl/UserLogin";
String get epLoginUrl => "$baseUrl/UserLogin/login";