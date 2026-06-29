import 'package:go_router/go_router.dart';
import 'package:auto_assist/features/splash/splash_screen.dart';
import 'package:auto_assist/features/home/home_screen.dart';
import 'package:auto_assist/features/diagnosis/diagnosis_screen.dart';
import 'package:auto_assist/features/result/result_screen.dart';
import 'package:auto_assist/features/history/history_screen.dart';
import 'package:auto_assist/features/settings/settings_screen.dart';
import 'package:auto_assist/data/models/diagnosis_result_model.dart';

class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String diagnosis = '/diagnosis';
  static const String result = '/result';
  static const String history = '/history';
  static const String settings = '/settings';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: AppRoutes.diagnosis,
      builder: (context, state) => const DiagnosisScreen(),
    ),
    GoRoute(
      path: AppRoutes.result,
      builder: (context, state) {
        final result = state.extra as DiagnosisResultModel;
        return ResultScreen(result: result);
      },
    ),
    GoRoute(
      path: AppRoutes.history,
      builder: (context, state) => const HistoryScreen(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
