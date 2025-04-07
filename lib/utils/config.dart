// Change this value to switch environments
const String environment = 'dev';

Map<String, String> apiBaseUrls = {
  'dev': 'http://192.168.1.10:1337',
  'prod': 'https://your-prod-domain.com'
};

String get baseUrl => apiBaseUrls[environment]!;

String get epContentGeneration => "$baseUrl/ai/generateContent";
String get epSignUp => "$baseUrl/UserLogin";
String get epLogin => "$baseUrl/UserLogin/login";