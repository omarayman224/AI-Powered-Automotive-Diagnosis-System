import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:auto_assist/core/routes/app_router.dart';
import 'package:auto_assist/core/theme/app_theme.dart';
import 'package:auto_assist/core/utils/providers.dart';
import 'package:auto_assist/data/models/diagnosis_result_model.dart';
import 'package:auto_assist/shared/widgets/shared_widgets.dart';
import 'package:auto_assist/core/utils/tap_scale.dart';

String _formatText(String text) {
  if (text.isEmpty) return text;
  return text
      .split(' ')
      .map((word) => word.isNotEmpty
          ? '${word[0].toUpperCase()}${word.substring(1)}'
          : word)
      .join(' ');
}

Future<void> _generatePdf(DiagnosisResultModel result) async {
  final pdf = pw.Document();

  final dateStr = DateFormat('dd MMM yyyy').format(result.timestamp);
  final timeStr = DateFormat('h:mm a').format(result.timestamp);
  final confidencePct =
      '${(result.confidence * 100).toStringAsFixed(0)}%';

  // Colors
  final primaryBlue = PdfColor.fromHex('#1565C0');
  final darkBg = PdfColor.fromHex('#0D1B2A');
  final lightBg = PdfColor.fromHex('#F4F7FF');
  final textDark = PdfColor.fromHex('#1A1A2E');
  final textGrey = PdfColor.fromHex('#6B7280');
  final severityColor = result.severity.toLowerCase() == 'high'
      ? PdfColor.fromHex('#C62828')
      : result.severity.toLowerCase() == 'low'
          ? PdfColor.fromHex('#2E7D32')
          : PdfColor.fromHex('#E65100');

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.zero,
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // ── COVER HEADER ──────────────────────────────────
            pw.Container(
              width: double.infinity,
              color: darkBg,
              padding: const pw.EdgeInsets.symmetric(
                  horizontal: 40, vertical: 32),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Logo row
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'FixfAI',
                            style: pw.TextStyle(
                              fontSize: 28,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            'AI-Powered Vehicle Diagnosis',
                            style: pw.TextStyle(
                              fontSize: 11,
                              color: PdfColor.fromHex('#90CAF9'),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      
                    ],
                  ),
                  pw.SizedBox(height: 28),

                  // Divider
                  pw.Container(
                      height: 0.5,
                      color: PdfColor.fromHex('#FFFFFF26')),
                  pw.SizedBox(height: 20),

                  // Title
                  pw.Text(
                    'Vehicle Diagnosis Report',
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                  pw.SizedBox(height: 16),

                  // Date / Time row
                  pw.Row(
                    children: [
                      _headerMeta('Generated on', dateStr,
                          PdfColor.fromHex('#90CAF9')),
                      pw.SizedBox(width: 32),
                      _headerMeta('Time', timeStr,
                          PdfColor.fromHex('#90CAF9')),
                    ],
                  ),
                ],
              ),
            ),

            // ── BODY ──────────────────────────────────────────
            pw.Expanded(
              child: pw.Container(
                color: lightBg,
                padding: const pw.EdgeInsets.all(40),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // ── TOP SUMMARY BOX ────────────────────────
                    pw.Container(
                      width: double.infinity,
                      padding: const pw.EdgeInsets.all(20),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.white,
                        borderRadius: pw.BorderRadius.circular(10),
                        border: pw.Border.all(
                            color: PdfColor.fromHex('#E0E7FF'), width: 1),
                        boxShadow: [
                          pw.BoxShadow(
                            color: PdfColor.fromHex('#1565C026'),
                            blurRadius: 8,
                            offset: const PdfPoint(0, 2),
                          ),
                        ],
                      ),
                      child: pw.Column(
                        children: [
                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: pw.CrossAxisAlignment.center,
                            children: [
                              pw.Column(
                                crossAxisAlignment:
                                    pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Text(
                                    'PREDICTED ISSUE',
                                    style: pw.TextStyle(
                                      fontSize: 9,
                                      fontWeight: pw.FontWeight.bold,
                                      color: primaryBlue,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  pw.SizedBox(height: 6),
                                  pw.Text(
                                    _formatText(result.symptom),
                                    style: pw.TextStyle(
                                      fontSize: 18,
                                      fontWeight: pw.FontWeight.bold,
                                      color: textDark,
                                    ),
                                  ),
                                ],
                              ),
                              // Confidence circle
                              pw.Container(
                                width: 70,
                                height: 70,
                                decoration: pw.BoxDecoration(
                                  shape: pw.BoxShape.circle,
                                  color: PdfColor.fromHex('#EFF6FF'),
                                  border: pw.Border.all(
                                      color: primaryBlue, width: 2),
                                ),
                                child: pw.Center(
                                  child: pw.Column(
                                    mainAxisAlignment:
                                        pw.MainAxisAlignment.center,
                                    children: [
                                      pw.Text(
                                        confidencePct,
                                        style: pw.TextStyle(
                                          fontSize: 16,
                                          fontWeight: pw.FontWeight.bold,
                                          color: primaryBlue,
                                        ),
                                      ),
                                      pw.Text(
                                        'conf.',
                                        style: pw.TextStyle(
                                          fontSize: 8,
                                          color: textGrey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          pw.SizedBox(height: 14),
                          pw.Container(
                              height: 0.5, color: PdfColor.fromHex('#E0E7FF')),
                          pw.SizedBox(height: 14),
                          // Severity row
                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(
                                'Severity Level',
                                style: pw.TextStyle(
                                    fontSize: 11, color: textGrey),
                              ),
                              pw.Container(
                                padding: const pw.EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 5),
                                decoration: pw.BoxDecoration(
                                  color: result.severity.toLowerCase() == 'high'
                                      ? PdfColor.fromHex('#FFEBEE')
                                      : result.severity.toLowerCase() == 'low'
                                          ? PdfColor.fromHex('#E8F5E9')
                                          : PdfColor.fromHex('#FFF3E0'),
                                  borderRadius: pw.BorderRadius.circular(20),
                                ),
                                child: pw.Text(
                                  result.severity.toUpperCase(),
                                  style: pw.TextStyle(
                                    fontSize: 10,
                                    fontWeight: pw.FontWeight.bold,
                                    color: severityColor,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(height: 22),

                    // ── DIAGNOSIS DETAILS TABLE ────────────────
                    _sectionTitle('Diagnosis Details', primaryBlue),
                    pw.SizedBox(height: 10),
                    pw.Container(
                      width: double.infinity,
                      decoration: pw.BoxDecoration(
                        color: PdfColors.white,
                        borderRadius: pw.BorderRadius.circular(10),
                        border: pw.Border.all(
                            color: PdfColor.fromHex('#E0E7FF')),
                      ),
                      child: pw.Table(
                        columnWidths: {
                          0: const pw.FlexColumnWidth(1.2),
                          1: const pw.FlexColumnWidth(2),
                        },
                        children: [
                          _tableHeader(primaryBlue),
                          _tableRow('Symptom',
                              _formatText(result.symptom), false, textDark, textGrey),
                          _tableRow('Affected System',
                              _formatText(result.system), true, textDark, textGrey),
                          _tableRow('Faulty Component',
                              _formatText(result.component), false, textDark, textGrey),
                          if (result.avgCost > 0)
                            _tableRow('Est. Repair Cost',
                                '\$${result.avgCost} avg.', true, textDark, textGrey),
                        ],
                      ),
                    ),
                    pw.SizedBox(height: 22),

                    // ── RECOMMENDATIONS ────────────────────────
                    if (result.recommendations.isNotEmpty) ...[
                      _sectionTitle('Recommendations', primaryBlue),
                      pw.SizedBox(height: 10),
                      ...result.recommendations.asMap().entries.map((entry) {
                        return pw.Padding(
                          padding: const pw.EdgeInsets.only(bottom: 10),
                          child: pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Container(
                                width: 22,
                                height: 22,
                                decoration: pw.BoxDecoration(
                                  color: primaryBlue,
                                  borderRadius: pw.BorderRadius.circular(6),
                                ),
                                child: pw.Center(
                                  child: pw.Text(
                                    '${entry.key + 1}',
                                    style: pw.TextStyle(
                                      fontSize: 10,
                                      fontWeight: pw.FontWeight.bold,
                                      color: PdfColors.white,
                                    ),
                                  ),
                                ),
                              ),
                              pw.SizedBox(width: 10),
                              pw.Expanded(
                                child: pw.Container(
                                  padding: const pw.EdgeInsets.symmetric(
                                      vertical: 4),
                                  child: pw.Text(
                                    _formatText(entry.value),
                                    style: pw.TextStyle(
                                        fontSize: 11, color: textDark),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      pw.SizedBox(height: 16),
                    ],

                    // ── USER DESCRIPTION ───────────────────────
                    _sectionTitle('User Description', primaryBlue),
                    pw.SizedBox(height: 10),
                    pw.Container(
                      width: double.infinity,
                      padding: const pw.EdgeInsets.all(16),
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromHex('#F1F5F9'),
                        borderRadius: pw.BorderRadius.circular(10),
                        border: pw.Border.all(
                            color: PdfColor.fromHex('#CBD5E1')),
                      ),
                      child: pw.Text(
                        '"${result.originalText}"',
                        style: pw.TextStyle(
                          fontSize: 11,
                          color: textGrey,
                          fontStyle: pw.FontStyle.italic,
                          lineSpacing: 4,
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 22),

                    // ── DISCLAIMER ─────────────────────────────
                    pw.Container(
                      width: double.infinity,
                      padding: const pw.EdgeInsets.all(12),
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromHex('#FFF8E1'),
                        borderRadius: pw.BorderRadius.circular(8),
                        border: pw.Border.all(
                            color: PdfColor.fromHex('#FFD54F')),
                      ),
                      child: pw.Text(
                        '⚠  This report is generated using Artificial Intelligence and should not replace professional inspection. Please consult a certified mechanic for accurate diagnosis.',
                        style: pw.TextStyle(
                          fontSize: 9.5,
                          color: PdfColor.fromHex('#795548'),
                          lineSpacing: 3,
                        ),
                      ),
                    ),

                    pw.SizedBox(height: 10),

                    // ── FOOTER ─────────────────────────────────
                    pw.Container(
                        height: 0.5, color: PdfColor.fromHex('#CBD5E1')),
                    pw.SizedBox(height: 8),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'Generated by FixfAI  •  AI-Powered Vehicle Diagnosis',
                          style: pw.TextStyle(
                              fontSize: 9, color: textGrey),
                        ),
                        pw.Text(
                          '$dateStr  •  $timeStr',
                          style: pw.TextStyle(
                              fontSize: 9, color: textGrey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );

  final bytes = await pdf.save();
  await Printing.sharePdf(
    bytes: bytes,
    filename: 'FixfAI_Report.pdf',
  );
}

// ── Helper widgets ─────────────────────────────────────────────────────────

pw.Widget _headerMeta(String label, String value, PdfColor valueColor) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        label.toUpperCase(),
        style: pw.TextStyle(
          fontSize: 8,
          color: PdfColor.fromHex('#90CAF9'),
          letterSpacing: 1,
        ),
      ),
      pw.SizedBox(height: 3),
      pw.Text(
        value,
        style: pw.TextStyle(
          fontSize: 13,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
        ),
      ),
    ],
  );
}

pw.Widget _sectionTitle(String title, PdfColor color) {
  return pw.Row(
    children: [
      pw.Container(
         width: 3, height: 14,
         decoration: pw.BoxDecoration(
              color: color,
              borderRadius: pw.BorderRadius.circular(2))),
      pw.SizedBox(width: 8),
      pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: 13,
          fontWeight: pw.FontWeight.bold,
          color: PdfColor.fromHex('#1A1A2E'),
        ),
      ),
    ],
  );
}

pw.TableRow _tableHeader(PdfColor primaryBlue) {
  return pw.TableRow(
    decoration: pw.BoxDecoration(
      color: PdfColor.fromHex('#EFF6FF'),
      borderRadius: const pw.BorderRadius.only(
        topLeft: pw.Radius.circular(10),
        topRight: pw.Radius.circular(10),
      ),
    ),
    children: [
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: pw.Text('Item',
            style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: primaryBlue,
                letterSpacing: 0.5)),
      ),
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: pw.Text('Value',
            style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: primaryBlue,
                letterSpacing: 0.5)),
      ),
    ],
  );
}

pw.TableRow _tableRow(String label, String value, bool shaded,
    PdfColor textDark, PdfColor textGrey) {
  return pw.TableRow(
    decoration: pw.BoxDecoration(
      color: shaded ? PdfColor.fromHex('#F8FAFF') : PdfColors.white,
    ),
    children: [
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: pw.Text(label,
            style: pw.TextStyle(fontSize: 11, color: textGrey)),
      ),
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: pw.Text(value,
            style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                color: textDark)),
      ),
    ],
  );
}

// ── Main Screen ────────────────────────────────────────────────────────────

class ResultScreen extends ConsumerWidget {
  final DiagnosisResultModel result;

  const ResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(darkModeProvider);
    final confidencePct = (result.confidence * 100).toStringAsFixed(0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnosis Result'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded),
            tooltip: 'Generate PDF Report',
            onPressed: () async {
              try {
                await _generatePdf(result);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Confidence Banner
              FadeInDown(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: AppColors.cardGradient,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Predicted Issue',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white60,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _formatText(result.symptom),
                              style: GoogleFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SeverityBadge(
                                severity: result.severity, large: true),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        children: [
                          Text(
                            '$confidencePct%',
                            style: GoogleFonts.inter(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Confidence',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Estimated Cost Card
              if (result.avgCost > 0)
                FadeInUp(
                  delay: const Duration(milliseconds: 100),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B5E20).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF2E7D32).withOpacity(0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF2E7D32).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.attach_money_rounded,
                            color: Color(0xFF2E7D32),
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Estimated Repair Cost',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? Colors.white54
                                      : AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '\$${result.avgCost}',
                                style: GoogleFonts.inter(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF2E7D32),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'avg.',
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
                ),
              const SizedBox(height: 16),

              // Details Card
              FadeInUp(
                delay: const Duration(milliseconds: 150),
                child: _SectionCard(
                  title: 'Diagnosis Details',
                  isDark: isDark,
                  child: Column(
                    children: [
                      InfoRow(
                        icon: Icons.troubleshoot_rounded,
                        label: 'Symptom',
                        value: _formatText(result.symptom),
                        iconColor: AppColors.primary,
                      ),
                      Divider(
                          color:
                              isDark ? Colors.white12 : AppColors.border),
                      InfoRow(
                        icon: Icons.settings_suggest_rounded,
                        label: 'Affected System',
                        value: _formatText(result.system),
                        iconColor: const Color(0xFF7B1FA2),
                      ),
                      Divider(
                          color:
                              isDark ? Colors.white12 : AppColors.border),
                      InfoRow(
                        icon: Icons.build_rounded,
                        label: 'Faulty Component',
                        value: _formatText(result.component),
                        iconColor: const Color(0xFFF57F17),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Severity Card
              FadeInUp(
                delay: const Duration(milliseconds: 250),
                child: _SeverityCard(
                    severity: result.severity, isDark: isDark),
              ),
              const SizedBox(height: 16),

              // Recommendations
              if (result.recommendations.isNotEmpty)
                FadeInUp(
                  delay: const Duration(milliseconds: 350),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recommendations',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...result.recommendations
                          .asMap()
                          .entries
                          .map((entry) {
                        final index = entry.key;
                        final rec = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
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
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.accent
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.accent,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    _formatText(rec),
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: isDark
                                          ? Colors.white
                                          : AppColors.textPrimary,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.accent,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              const SizedBox(height: 16),

              // Original Text Card
              FadeInUp(
                delay: const Duration(milliseconds: 400),
                child: _SectionCard(
                  title: 'Your Description',
                  isDark: isDark,
                  child: Text(
                    '"${result.originalText}"',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: isDark
                          ? Colors.white70
                          : AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                      height: 1.6,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Generate PDF Button
              FadeInUp(
                delay: const Duration(milliseconds: 420),
                child: TapScale(
                  onTap: () => _generatePdf(result),
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 20),
                        SizedBox(width: 10),
                        Text('Generate PDF Report',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 15)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Buttons
              FadeInUp(
                delay: const Duration(milliseconds: 450),
                child: Row(
                  children: [
                    Expanded(
                      child: TapScale(
                               onTap: () async {
                                 await Future.delayed(const Duration(milliseconds: 250));
                                 context.push(AppRoutes.history);
                                },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isDark ? Colors.white24 : AppColors.border,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.history_rounded,
                                  size: 18,
                                  color: isDark ? Colors.white : AppColors.textPrimary),
                              const SizedBox(width: 8),
                              Text('History',
                                  style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: isDark ? Colors.white : AppColors.textPrimary)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TapScale(
                               onTap: () async {
                                  await Future.delayed(const Duration(milliseconds: 250));
                                  ref.read(diagnosisProvider.notifier).reset();
                                  context.go(AppRoutes.home);
                                  context.push(AppRoutes.diagnosis);
                                },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_rounded, color: Colors.white, size: 20),
                              SizedBox(width: 8),
                              Text('New Diagnosis',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final bool isDark;

  const _SectionCard({
    required this.title,
    required this.child,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF1E2D45) : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white54 : AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _SeverityCard extends StatelessWidget {
  final String severity;
  final bool isDark;

  const _SeverityCard({required this.severity, required this.isDark});

  Color get _color {
    switch (severity.toLowerCase()) {
      case 'low':
        return AppColors.severityLow;
      case 'medium':
        return AppColors.severityMedium;
      case 'high':
        return AppColors.severityHigh;
      case 'critical':
        return AppColors.severityCritical;
      default:
        return AppColors.severityMedium;
    }
  }

  IconData get _icon {
    switch (severity.toLowerCase()) {
      case 'low':
        return Icons.check_circle_rounded;
      case 'medium':
        return Icons.warning_rounded;
      case 'high':
        return Icons.error_rounded;
      case 'critical':
        return Icons.dangerous_rounded;
      default:
        return Icons.shield_rounded;
    }
  }

  String get _description {
    switch (severity.toLowerCase()) {
      case 'low':
        return 'Minor issue. Schedule maintenance at your convenience.';
      case 'medium':
        return 'Moderate issue. Plan a service visit in the next few days.';
      case 'high':
        return 'Serious issue. Visit a mechanic as soon as possible.';
      case 'critical':
        return 'Urgent! Do not drive. Seek immediate mechanical assistance.';
      default:
        return 'Visit a certified mechanic for further inspection.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: _color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(_icon, color: _color, size: 34),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Severity: $severity',
                  style: GoogleFonts.inter(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _color,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _description,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: isDark
                        ? Colors.white70
                        : AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}