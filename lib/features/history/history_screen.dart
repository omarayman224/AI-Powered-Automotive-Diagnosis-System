import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:auto_assist/core/routes/app_router.dart';
import 'package:auto_assist/core/theme/app_theme.dart';
import 'package:auto_assist/core/utils/providers.dart';
import 'package:auto_assist/shared/widgets/shared_widgets.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(darkModeProvider);
    final historyAsync = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnosis History'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          historyAsync.when(
            data: (list) => list.isEmpty
                ? const SizedBox()
                : IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => _showClearDialog(context, ref),
                    tooltip: 'Clear History',
                  ),
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
          ),
        ],
      ),
      body: historyAsync.when(
        data: (list) {
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.history_rounded,
              title: 'No diagnoses yet',
              subtitle: 'Your diagnosis history will appear here\nafter your first scan.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(22),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final result = list[i];
              return HistoryCard(
                result: result,
                onTap: () async {
                  await Future.delayed(const Duration(milliseconds: 250));
                  context.push(AppRoutes.result, extra: result);
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text(
            'Failed to load history',
            style: GoogleFonts.inter(color: Colors.red),
          ),
        ),
      ),
    );
  }

  void _showClearDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Clear History',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'This will delete all your past diagnoses. This action cannot be undone.',
          style: GoogleFonts.inter(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(historyRepositoryProvider).clearHistory();
              ref.invalidate(historyProvider);
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
