import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../data/models/hadeethenc_entry.dart';

/// Modal bottom sheet displaying the full, untruncated transcript, scholarly
/// commentary, authenticity grade, deductions, and upstream provenance
/// for a Hadith verified through HadeethEnc.com.
///
/// Designed to satisfy all 7 HadeethEnc licensing conditions:
/// - Verbatim translation (Condition 1)
/// - Clear attribution to publisher and source (Condition 2)
/// - Declared translation version (Condition 3)
/// - Retention of full transcript and scholarly commentary (Condition 4)
/// - Clear contact information for submitting notes/corrections (Condition 5)
/// - Ad-free, dignified presentation (Condition 7)
class HadeethEncDetailSheet extends StatelessWidget {
  const HadeethEncDetailSheet({
    super.key,
    required this.entry,
  });

  final HadeethEncEntry entry;

  static Future<void> show(BuildContext context, HadeethEncEntry entry) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => HadeethEncDetailSheet(entry: entry),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');

    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final subtleColor = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final primaryColor = isDark ? AppColors.gold : AppColors.tealPrimary;
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryTextColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag handle
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Scrollable content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    // Source Attribution Header Banner
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: subtleColor,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(
                          color: primaryColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.verified, size: 18, color: primaryColor),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  isArabic
                                      ? 'موسوعة الأحاديث النبوية (HadeethEnc.com)'
                                      : 'Verified Entry: HadeethEnc.com',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: primaryColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'ID: ${entry.id}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isArabic
                              ? 'الناشر: ${entry.publisher} • نسخة الترجمة: ${entry.version}'
                              : 'Publisher: ${entry.publisher} • Version: ${entry.version}',
                            style: TextStyle(
                              fontSize: 11,
                              color: secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Number & Match Classification
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          entry.matchClassification.isNotEmpty
                              ? (isArabic ? 'دعاء / ذكر رقم ${entry.nawawiNumber}' : 'Supplication #${entry.nawawiNumber}')
                              : (isArabic ? 'الحديث ${entry.nawawiNumber}' : 'Hadith ${entry.nawawiNumber}'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                        if (entry.matchClassification.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: entry.matchClassification == 'EXACT_MATCH'
                                  ? Colors.teal.withValues(alpha: 0.15)
                                  : (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: entry.matchClassification == 'EXACT_MATCH'
                                    ? Colors.teal.withValues(alpha: 0.4)
                                    : (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              entry.matchClassification == 'EXACT_MATCH'
                                  ? (isArabic ? 'مطابق لأذكار نور' : 'Exact Match')
                                  : (entry.matchClassification == 'SEPARATE_ITEM'
                                      ? (isArabic ? 'دعاء مستقل' : 'Standalone Dhikr')
                                      : (isArabic ? 'صيغة متعلقة' : 'Related Variant')),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: entry.matchClassification == 'EXACT_MATCH'
                                    ? Colors.teal
                                    : (isDark ? AppColors.gold : AppColors.tealPrimary),
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (entry.matchedNoorId.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        isArabic ? 'المرجع في نور: ${entry.matchedNoorId}' : 'NOOR Reference: ${entry.matchedNoorId}',
                        style: TextStyle(
                          fontSize: 11,
                          color: secondaryTextColor,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      entry.title,
                      style: AppTypography.cardTitle(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Arabic Matn Section
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: subtleColor,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            isArabic ? 'المتن العربي المعتمد' : 'Classical Arabic Text',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                            ),
                            textAlign: isArabic ? TextAlign.right : TextAlign.left,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            entry.hadeethAr,
                            style: AppTypography.hadithArabic(context),
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                          ),
                          if (entry.attributionAr.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              entry.attributionAr,
                              style: TextStyle(
                                fontSize: 11,
                                color: secondaryTextColor,
                                fontWeight: FontWeight.w500,
                              ),
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.right,
                            ),
                          ],
                          if (entry.gradeAr.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              'درجة الحديث: ${entry.gradeAr}',
                              style: TextStyle(
                                fontSize: 11,
                                color: primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.right,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Full English Translation Section
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: subtleColor,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(
                          color: primaryColor.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isArabic ? 'الترجمة الإنجليزية المعتمدة (Verbatim)' : 'Authorized English Translation',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              if (entry.grade.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                                  ),
                                  child: Text(
                                    entry.grade,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            entry.hadeeth,
                            style: AppTypography.bodyMedium(context).copyWith(
                              height: 1.5,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            entry.attribution,
                            style: TextStyle(
                              fontSize: 12,
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Scholarly Commentary (Sharh) Section
                    if (entry.explanation.isNotEmpty) ...[
                      Text(
                        isArabic ? 'الشرح المعتمد' : 'Scholarly Commentary (Sharh)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: subtleColor,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                        child: Text(
                          entry.explanation,
                          style: AppTypography.bodySmall(context).copyWith(
                            height: 1.5,
                            color: textColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // Key Deductions & Benefits (Fawa'id) Section
                    if (entry.hints.isNotEmpty) ...[
                      Text(
                        isArabic ? 'الفوائد والدروس المستفادة' : 'Key Deductions & Benefits',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: subtleColor,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < entry.hints.length; i++) ...[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4, right: 6),
                                    child: Icon(Icons.circle, size: 6, color: primaryColor),
                                  ),
                                  Expanded(
                                    child: Text(
                                      entry.hints[i],
                                      style: AppTypography.bodySmall(context).copyWith(
                                        height: 1.4,
                                        color: textColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (i < entry.hints.length - 1)
                                const SizedBox(height: 6),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // Provenance & Feedback Policy Notice
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(
                          color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info_outline, size: 16, color: primaryColor),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  isArabic
                                      ? 'ملاحظات الترجمة وحفظ الحقوق (شروط الترخيص)'
                                      : 'License Conditions & Feedback Route',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isArabic
                                ? 'تم الحفاظ على نص الترجمة والشرح والمعلومات التوثيقية كاملة دون أي تعديل أو حذف التزاماً بشروط النشر الصادرة عن HadeethEnc.com. لإبداء أي ملاحظة أو تصحيح على الترجمة، يرجى مراسلة المصدر مباشرة عبر البريد الإلكتروني: info@hadeethenc.com.'
                                : 'All translation texts, scholarly commentary, and attribution are preserved verbatim without truncation or alteration per HadeethEnc republication terms. To submit feedback or notes regarding this translation, contact the upstream publisher directly at: info@hadeethenc.com.',
                            style: TextStyle(
                              fontSize: 11,
                              color: secondaryTextColor,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: primaryColor,
                              side: BorderSide(color: primaryColor),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.copy, size: 18),
                            label: Text(
                              isArabic ? 'نسخ النص والشرح' : 'Copy All Text',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                            onPressed: () async {
                              final fullCopy = '''
Hadith ${entry.nawawiNumber}: ${entry.title}

[Arabic]
${entry.hadeethAr}

[English Translation - ${entry.publisher}]
${entry.hadeeth}

[Attribution]
${entry.attribution} (${entry.grade})

[Scholarly Commentary]
${entry.explanation}

[Benefits & Deductions]
${entry.hints.map((h) => '• $h').join('\n')}

[Source & Provenance]
Source: HadeethEnc.com (ID: ${entry.id})
Version: ${entry.version}
Notes/Feedback: info@hadeethenc.com
''';
                              await Clipboard.setData(ClipboardData(text: fullCopy.trim()));
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isArabic
                                          ? 'تم نسخ الحديث والشرح المعتمد كاملاً إلى الحافظة'
                                          : 'Hadith, translation, and commentary copied to clipboard',
                                    ),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        AccessibleTapTarget(
                          semanticLabel: isArabic ? 'إغلاق' : 'Close',
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: primaryColor,
                              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                            ),
                            child: Text(
                              isArabic ? 'إغلاق' : 'Close',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.darkBackground : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
