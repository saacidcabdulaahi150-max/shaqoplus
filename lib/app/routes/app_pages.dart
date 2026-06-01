import 'package:get/get.dart';
import '../../presentation/screens/splash_screen.dart';
import '../../presentation/screens/onboarding_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/auth/forgot_password_screen.dart';
import '../../presentation/screens/placeholder_screen.dart';
import '../bindings/auth_binding.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_page.dart';

part 'app_routes.dart';  // ✅ part waa in ay imports ka dambe timaaddo

class AppPages {
  static const initial = AppRoutes.splash;

  static final routes = [
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(name: AppRoutes.onboarding, page: () => const OnboardingScreen()),
    GetPage(name: AppRoutes.login, page: () => LoginScreen(), binding: AuthBinding()),
    GetPage(name: AppRoutes.register, page: () => RegisterScreen(), binding: AuthBinding()),
    GetPage(name: AppRoutes.forgotPassword, page: () => ForgotPasswordScreen(), binding: AuthBinding()),
    GetPage(name: AppRoutes.home, page: () => const HomePage(), binding: HomeBinding()),
    GetPage(
      name: AppRoutes.myApplications,
      page: () => const PlaceholderScreen(title: 'My Applications'),
    ),
    GetPage(
      name: AppRoutes.jobSearch,
      page: () => const PlaceholderScreen(title: 'Job Search'),
    ),
  ];
}