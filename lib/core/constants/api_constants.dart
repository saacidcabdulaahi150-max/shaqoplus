class AppConstants {
  static const String appName = 'JobFinder';
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

  // Storage buckets
  static const String resumesBucket = 'resumes';
  static const String avatarsBucket = 'avatars';
  static const String companyLogosBucket = 'company_logos';

  // Pagination
  static const int defaultPageSize = 10;
  static const int maxPageSize = 50;

  // Cache keys
  static const String userSessionKey = 'user_session';
  static const String themeModeKey = 'theme_mode';
  static const String onboardingSeenKey = 'onboarding_seen';

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Job types
  static const List<String> jobTypes = [
    'full-time', 'part-time', 'contract', 'internship', 'remote'
  ];

  // Experience levels
  static const List<String> experienceLevels = [
    'entry', 'junior', 'mid', 'senior', 'lead'
  ];
}