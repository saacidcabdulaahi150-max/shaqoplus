class AppConstants {
  static const String appName = 'JobFinder';
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

  static const String resumesBucket = 'resumes';
  static const String avatarsBucket = 'avatars';
  static const String companyLogosBucket = 'company_logos';

  static const int defaultPageSize = 10;
  static const String userSessionKey = 'user_session';
  static const String themeModeKey = 'theme_mode';
  static const String onboardingSeenKey = 'onboarding_seen';
  static const String isOnboardingSeenKey = onboardingSeenKey;

  static const Duration splashDuration = Duration(seconds: 2);
  static const Duration animationDuration = Duration(milliseconds: 900);

  static const List<Map<String, String>> companyBanners = [
    {'company': 'Google', 'jobs': '24 open roles'},
    {'company': 'Microsoft', 'jobs': '18 open roles'},
    {'company': 'Amazon', 'jobs': '32 open roles'},
  ];
}