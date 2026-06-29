  import 'package:flutter/material.dart';
  import 'package:flutter_riverpod/flutter_riverpod.dart';
  import 'package:go_router/go_router.dart';
  import 'package:google_fonts/google_fonts.dart';
  import 'package:auto_assist/core/theme/app_theme.dart';
  import 'package:auto_assist/core/utils/providers.dart';
  import 'package:auto_assist/core/constants/app_constants.dart';

  class SettingsScreen extends ConsumerWidget {
    const SettingsScreen({super.key});

    @override
    Widget build(BuildContext context, WidgetRef ref) {
      final isDark = ref.watch(darkModeProvider);

      return Scaffold(
        appBar: AppBar(
          title: const Text('Settings'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            // Appearance
            _SectionHeader(title: 'Appearance', isDark: isDark),
            _SettingsTile(
              icon: Icons.dark_mode_rounded,
              title: 'Dark Mode',
              isDark: isDark,
              trailing: Switch(
                value: isDark,
                onChanged: (_) =>
                    ref.read(darkModeProvider.notifier).toggle(),
                activeColor: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),

            // About
            _SectionHeader(title: 'About', isDark: isDark),
            _SettingsTile(
              icon: Icons.info_rounded,
              title: 'App Version',
              subtitle: AppConstants.appVersion,
              isDark: isDark,
            ),
            _SettingsTile(
              icon: Icons.school_rounded,
              title: 'Graduation Project',
              subtitle: 'AI-Powered Automotive Diagnosis System',
              isDark: isDark,
            ),
            _SettingsTile(
              icon: Icons.psychology_rounded,
              title: 'AI Model',
              subtitle: 'Multi-task BERT for Automotive Diagnosis',
              isDark: isDark,
            ),
            const SizedBox(height: 24),

            // How the model works
            _SectionHeader(title: 'How AI Works', isDark: isDark),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF1E2D45) : AppColors.border,
                ),
              ),
              child: Column(
                children: [
                  _ModelStep(
                    step: '1',
                    text: 'You describe your vehicle problem in natural language',
                    isDark: isDark,
                  ),
                  _ModelStep(
                    step: '2',
                    text: 'BERT model processes the text and extracts features',
                    isDark: isDark,
                  ),
                  _ModelStep(
                    step: '3',
                    text: 'Multi-task heads predict Symptom, System, Component & Severity',
                    isDark: isDark,
                  ),
                  _ModelStep(
                    step: '4',
                    text: 'Results are returned with confidence scores',
                    isDark: isDark,
                    isLast: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }

  class _SectionHeader extends StatelessWidget {
    final String title;
    final bool isDark;

    const _SectionHeader({required this.title, required this.isDark});

    @override
    Widget build(BuildContext context) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          title.toUpperCase(),
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white38 : AppColors.textSecondary,
            letterSpacing: 1.2,
          ),
        ),
      );
    }
  }

  class _SettingsTile extends StatelessWidget {
    final IconData icon;
    final String title;
    final String? subtitle;
    final Widget? trailing;
    final bool isDark;

    const _SettingsTile({
      required this.icon,
      required this.title,
      this.subtitle,
      this.trailing,
      required this.isDark,
    });

    @override
    Widget build(BuildContext context) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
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
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: isDark ? Colors.white54 : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      );
    }
  }

  class _ModelStep extends StatelessWidget {
    final String step;
    final String text;
    final bool isDark;
    final bool isLast;

    const _ModelStep({
      required this.step,
      required this.text,
      required this.isDark,
      this.isLast = false,
    });

    @override
    Widget build(BuildContext context) {
      return Padding(
        padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  step,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  text,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: isDark ? Colors.white70 : AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
  }
