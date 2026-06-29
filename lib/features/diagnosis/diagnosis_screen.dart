import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:auto_assist/core/routes/app_router.dart';
import 'package:auto_assist/core/theme/app_theme.dart';
import 'package:auto_assist/core/utils/providers.dart';
import 'package:auto_assist/core/utils/tap_scale.dart';

class DiagnosisScreen extends ConsumerStatefulWidget {
  const DiagnosisScreen({super.key});

  @override
  ConsumerState<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends ConsumerState<DiagnosisScreen> {
  final _controller = TextEditingController();
  int _charCount = 0;
  static const int _minChars = 10;

  final List<Map<String, String>> _examples = [
    {
      'icon': '🔊',
      'title': 'Engine Knock',
      'text': 'My engine makes a knocking sound when accelerating',
    },
    {
      'icon': '🚗',
      'title': 'Car Vibration',
      'text': 'The car vibrates heavily at speeds above 80 km/h',
    },
    {
      'icon': '🛑',
      'title': 'Brake Noise',
      'text': 'My brakes squeal every time I slow down',
    },
    {
      'icon': '⚠️',
      'title': 'Warning Light',
      'text': 'Engine warning light is on and car feels sluggish',
    },
    {
      'icon': '🌡️',
      'title': 'Overheating',
      'text': 'temperature gauge rising quickly',
    },
  ];

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() => _charCount = _controller.text.length);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _analyze() async {
    final text = _controller.text.trim();
    if (text.length < _minChars) return;

    await Future.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    ref.read(diagnosisProvider.notifier).setLoading();
    await Future.delayed(const Duration(seconds: 3));

    final result = await ref.read(diagnosisProvider.notifier).diagnose(text);

    if (!mounted) return;

    if (result != null) {
      context.push(AppRoutes.result, extra: result);
    } else {
      final error = ref.read(diagnosisProvider).errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? 'Something went wrong. Please try again.'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(darkModeProvider);
    final diagState = ref.watch(diagnosisProvider);
    final isLoading = diagState.status == DiagnosisStatus.loading;
    final canSubmit = _charCount >= _minChars && !isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Diagnosis'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: isLoading
          ? _LoadingView(isDark: isDark)
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeInDown(
                      child: Text(
                        'What\'s wrong with your vehicle?',
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color:
                              isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FadeInDown(
                      delay: const Duration(milliseconds: 100),
                      child: Text(
                        'Describe the problem as clearly as you can. The more detail, the better the diagnosis.',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: isDark
                              ? Colors.white54
                              : AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Input Field
                    FadeInUp(
                      delay: const Duration(milliseconds: 150),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.surfaceDark
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _charCount >= _minChars
                                ? AppColors.primary
                                : (isDark
                                    ? const Color(0xFF1E2D45)
                                    : AppColors.border),
                            width: _charCount >= _minChars ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            TextField(
                              controller: _controller,
                              maxLines: 7,
                              minLines: 7,
                              autocorrect: true,
                              enableSuggestions: true,
                              keyboardType: TextInputType.multiline,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: InputDecoration(
                                hintText:
                                    'e.g. My engine vibrates when I accelerate, and I hear a clicking noise...',
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.all(18),
                                hintStyle: GoogleFonts.inter(
                                  color: isDark
                                      ? Colors.white30
                                      : AppColors.textHint,
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textPrimary,
                                height: 1.6,
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(18, 0, 18, 14),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _charCount < _minChars
                                        ? 'Minimum ${_minChars - _charCount} more characters'
                                        : '✓ Ready to analyze',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: _charCount >= _minChars
                                          ? AppColors.accent
                                          : (isDark
                                              ? Colors.white38
                                              : AppColors.textHint),
                                    ),
                                  ),
                                  Text(
                                    '$_charCount',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: isDark
                                          ? Colors.white38
                                          : AppColors.textHint,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Quick Examples
                    FadeInUp(
                      delay: const Duration(milliseconds: 250),
                      child: Text(
                        'Quick Examples',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeInUp(
                      delay: const Duration(milliseconds: 300),
                      child: SizedBox(
                        height: 120,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _examples.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (context, i) {
                            final example = _examples[i];
                            return TapScale(
                              onTap: () {
                                _controller.text = example['text']!;
                                _controller.selection =
                                    TextSelection.fromPosition(
                                  TextPosition(
                                      offset: example['text']!.length),
                                );
                              },
                              child: Container(
                                width: 120,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.surfaceDark
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isDark
                                        ? const Color(0xFF1E2D45)
                                        : AppColors.border,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary
                                          .withOpacity(0.05),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      example['icon']!,
                                      style:
                                          const TextStyle(fontSize: 26),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      example['title']!,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? Colors.white
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Analyze Button
                    FadeInUp(
                      delay: const Duration(milliseconds: 350),
                      child: TapScale(
                        onTap: canSubmit ? _analyze : null,
                        scale: canSubmit ? 0.96 : 1.0,
                        child: Container(
                          width: double.infinity,
                          height: 56,
                          decoration: BoxDecoration(
                            color: canSubmit
                                ? AppColors.primary
                                : (isDark
                                    ? Colors.white12
                                    : AppColors.surfaceVariant),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.psychology_rounded,
                                size: 22,
                                color: canSubmit
                                    ? Colors.white
                                    : (isDark
                                        ? Colors.white38
                                        : AppColors.textHint),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Analyze with AI',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: canSubmit
                                      ? Colors.white
                                      : (isDark
                                          ? Colors.white38
                                          : AppColors.textHint),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _LoadingView extends StatefulWidget {
  final bool isDark;
  const _LoadingView({required this.isDark});

  @override
  State<_LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<_LoadingView>
    with SingleTickerProviderStateMixin {
  int _stepIndex = 0;
  late AnimationController _progressController;

  final List<String> _steps = [
    'Analyzing symptoms...',
    'Predicting system...',
    'Detecting component...',
    'Calculating severity...',
    'Preparing result...',
  ];

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..forward();

    _runSteps();
  }

  void _runSteps() async {
    for (int i = 0; i < _steps.length; i++) {
      if (!mounted) return;
      setState(() => _stepIndex = i);
      await Future.delayed(const Duration(milliseconds: 600));
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.8, end: 1.0),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeInOut,
              builder: (_, val, child) => Transform.scale(
                scale: val,
                child: child,
              ),
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.35),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.psychology_rounded,
                  size: 54,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 36),
            Text(
              'AI is analyzing...',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: widget.isDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.2),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: Text(
                _steps[_stepIndex],
                key: ValueKey(_stepIndex),
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: widget.isDark
                      ? Colors.white54
                      : AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 36),
            SizedBox(
              width: 200,
              child: AnimatedBuilder(
                animation: _progressController,
                builder: (_, __) => LinearProgressIndicator(
                  value: _progressController.value,
                  backgroundColor: widget.isDark
                      ? Colors.white12
                      : AppColors.surfaceVariant,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primary),
                  borderRadius: BorderRadius.circular(10),
                  minHeight: 6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}