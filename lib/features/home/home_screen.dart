import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:dio/dio.dart';
import 'package:auto_assist/core/routes/app_router.dart';
import 'package:auto_assist/core/theme/app_theme.dart';
import 'package:auto_assist/core/utils/providers.dart';
import 'package:auto_assist/core/constants/app_constants.dart';
import 'package:auto_assist/core/utils/tap_scale.dart';

final serverStatusProvider = StateProvider<bool>((ref) => false);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with RouteAware {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(historyProvider);
      _checkServer();
    });
  }

  Future<void> _checkServer() async {
    try {
      final dio = Dio();
      dio.options.validateStatus = (status) => true;
      final response = await dio.get(
        '${AppConstants.baseUrl}/',
        options: Options(
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
          headers: {
            'ngrok-skip-browser-warning': 'true',
            'User-Agent': 'AutoAssist/1.0',
          },
        ),
      );
      if (mounted) {
        ref.read(serverStatusProvider.notifier).state =
            response.statusCode == 200;
      }
    } catch (_) {
      if (mounted) ref.read(serverStatusProvider.notifier).state = false;
    }
  }

  Future<void> _onRefresh() async {
    ref.invalidate(historyProvider);
    await _checkServer();
    await Future.delayed(const Duration(milliseconds: 800));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(darkModeProvider);
    final historyAsync = ref.watch(historyProvider);
    final isOnline = ref.watch(serverStatusProvider);
    final diagnosisCount = historyAsync.when(
      data: (list) => list.length,
      loading: () => 0,
      error: (_, __) => 0,
    );

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeInDown(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                const Icon(Icons.directions_car_rounded,
                                    color: Colors.white, size: 22),
                                Positioned(
                                  right: 6,
                                  bottom: 6,
                                  child: Container(
                                    width: 14,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      color: AppColors.accent,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: Colors.white, width: 1.5),
                                    ),
                                    child: const Center(
                                      child: Text('AI',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 5,
                                              fontWeight: FontWeight.w900)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Auto Assist',
                                  style: GoogleFonts.inter(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? Colors.white
                                          : AppColors.textPrimary)),
                              Text('AI-Powered Vehicle Diagnosis',
                                  style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: isDark
                                          ? Colors.white54
                                          : AppColors.textSecondary)),
                            ],
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () async {
                              await Future.delayed(const Duration(milliseconds: 200));
                              await context.push(AppRoutes.history);
                              ref.invalidate(historyProvider);
                            },
                            icon: Icon(Icons.history_rounded,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textPrimary),
                          ),
                          IconButton(
                            onPressed: () async {
                              await Future.delayed(const Duration(milliseconds: 200));
                              context.push(AppRoutes.settings);
                            },
                            icon: Icon(Icons.settings_rounded,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Main CTA Card
                FadeInUp(
                  delay: const Duration(milliseconds: 150),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      gradient: AppColors.cardGradient,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.build_rounded,
                              color: Colors.white, size: 28),
                        ),
                        const SizedBox(height: 20),
                        Text('Start New Diagnosis',
                            style: GoogleFonts.inter(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                        const SizedBox(height: 8),
                        Text(
                            'Describe your vehicle issue and let AI analyze it in seconds.',
                            style: GoogleFonts.inter(
                                fontSize: 14,
                                color: Colors.white70,
                                height: 1.5)),
                        const SizedBox(height: 24),
                        TapScale(
                          onTap: () async {
                            await Future.delayed(const Duration(milliseconds: 250));
                            if (mounted) {
                              await context.push(AppRoutes.diagnosis);
                              ref.invalidate(historyProvider);
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: Text('Start Diagnosis',
                                  style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                      color: AppColors.primary)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Stats Row
                FadeInUp(
                  delay: const Duration(milliseconds: 250),
                  child: Row(
                    children: [
                      _StatCard(
                        icon: Icons.analytics_rounded,
                        label: 'Total Diagnoses',
                        value: '$diagnosisCount',
                        color: AppColors.primary,
                        isDark: isDark,
                      ),
                      const SizedBox(width: 12),
                      // Server Status Card
                      Expanded(
                        child: TapScale(
                          onTap: _checkServer,
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.surfaceDark
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF1E2D45)
                                    : AppColors.border,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: isOnline
                                        ? Colors.green.withOpacity(0.1)
                                        : Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: isOnline
                                            ? Colors.green
                                            : Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  isOnline
                                      ? '🟢 Online'
                                      : '🔴 Offline',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: isOnline
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text('AI Status',
                                    style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: isDark
                                            ? Colors.white54
                                            : AppColors.textSecondary)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // How it works
                FadeInUp(
                  delay: const Duration(milliseconds: 350),
                  child: Text('How it works',
                      style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? Colors.white
                              : AppColors.textPrimary)),
                ),
                const SizedBox(height: 14),
                ...[
                  _HowItWorksStep(
                      number: '1',
                      title: 'Describe the issue',
                      subtitle: 'Type what you notice about your vehicle',
                      isDark: isDark,
                      delay: 400),
                  _HowItWorksStep(
                      number: '2',
                      title: 'AI analyzes it',
                      subtitle: 'Our model processes the problem instantly',
                      isDark: isDark,
                      delay: 480),
                  _HowItWorksStep(
                      number: '3',
                      title: 'Get the diagnosis',
                      subtitle:
                          'Receive system, component, and severity info',
                      isDark: isDark,
                      delay: 560),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool isDark;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? const Color(0xFF1E2D45) : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 14),
            Text(value,
                style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : AppColors.textPrimary)),
            const SizedBox(height: 2),
            Text(label,
                style: GoogleFonts.inter(
                    fontSize: 12,
                    color: isDark
                        ? Colors.white54
                        : AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _HowItWorksStep extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;
  final bool isDark;
  final int delay;

  const _HowItWorksStep({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.isDark,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return FadeInLeft(
      delay: Duration(milliseconds: delay),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? const Color(0xFF1E2D45) : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(number,
                    style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Colors.white
                              : AppColors.textPrimary)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: GoogleFonts.inter(
                          fontSize: 12,
                          color: isDark
                              ? Colors.white54
                              : AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}