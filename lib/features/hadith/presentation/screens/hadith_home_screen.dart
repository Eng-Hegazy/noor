import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_state_widget.dart';
import '../../../../core/utils/perf_tracker.dart';
import '../../../../data/models/hadeethenc_entry.dart';
import '../../../../data/repositories/hadeethenc_repository.dart';
import '../../../../data/repositories/hadith_repository.dart';
import '../../../sharing/presentation/screens/sharing_home_screen.dart';
import '../widgets/hadeethenc_detail_sheet.dart';

/// Authentic, complete Hadith collection from the Forty Hadith of Imam An-Nawawi (الأربعين النووية).
///
/// Features authentic, untruncated Hadith texts with full canonical attribution
/// (Sahih al-Bukhari, Sahih Muslim, etc.) and complete Hadith Jibril.
class HadithHomeScreen extends ConsumerStatefulWidget {
  const HadithHomeScreen({super.key});

  /// Exposes the complete 42 Hadith collection from [HadithRepository].
  static List<HadithItem> get hadithList => const HadithRepository().getAllHadiths();

  @override
  ConsumerState<HadithHomeScreen> createState() => _HadithHomeScreenState();
}

class _HadithHomeScreenState extends ConsumerState<HadithHomeScreen> {
  String _searchQuery = '';
  bool _showAllFortyTwo = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PerfTracker.finish('OpenHadithScreen', 'HadithScreenUsable');
      ref.read(hadeethEncRepositoryProvider).initialize().then((_) {
        if (mounted) setState(() {});
      });
    });
  }

  List<HadithItem> get _filteredHadiths {
    const repo = HadithRepository();
    final baseList = _showAllFortyTwo ? repo.getAllFortyTwoHadiths() : repo.getAllHadiths();
    if (_searchQuery.trim().isEmpty) return baseList;
    final clean = _searchQuery.trim().toLowerCase();
    final encRepo = ref.read(hadeethEncRepositoryProvider);
    return baseList.where((h) {
      if (repo.searchHadiths(_searchQuery).contains(h)) return true;
      final enc = encRepo.getByNawawiNumber(h.number);
      if (enc != null && enc.hadeeth.toLowerCase().contains(clean)) return true;
      return false;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');

    final items = _filteredHadiths;
    final encRepo = ref.watch(hadeethEncRepositoryProvider);

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(l10n.navHadith),
        showSettings: true,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.base,
                AppSpacing.md,
                AppSpacing.base,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Card
                  AppCard(
                    backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                    padding: AppSpacing.cardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _showAllFortyTwo
                              ? (isArabic ? 'الأربعين النووية كاملة (المتن العربي المعتمد)' : 'The Complete Forty Hadith (Verified Arabic Text)')
                              : (isArabic ? 'مختارات من الأربعين النووية (المتن العربي المعتمد)' : 'Selected Forty Hadith (Verified Arabic Text)'),
                          style: AppTypography.cardTitle(context).copyWith(
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _showAllFortyTwo
                              ? (isArabic
                                  ? 'للإمام يحيى بن شرف النووي رحمه الله. ٤٢ حديثاً صحيحاً موثقاً من الصحيحين والسنن مع التراجم والشروح المعتمدة من HadeethEnc.com.'
                                  : 'By Imam Yahya ibn Sharaf an-Nawawi. 42 authentic hadiths verified with canonical citations and verified HadeethEnc commentary.')
                              : (isArabic
                                  ? 'للإمام يحيى بن شرف النووي رحمه الله. ٢٠ حديثاً صحيحاً موثقاً من الصحيحين والسنن (المتن معتمد؛ التراجم والشروح المعتمدة متاحة عبر HadeethEnc.com).'
                                  : 'By Imam Yahya ibn Sharaf an-Nawawi. 20 authentic hadiths verified with canonical citations (verified HadeethEnc translations available).'),
                          style: AppTypography.bodySmall(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Search Field
                  AppSearchField(
                    hintText: isArabic ? 'ابحث في الأحاديث أو العناوين...' : 'Search Hadith or titles...',
                    margin: EdgeInsets.zero,
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Collection Scope Filter Chips
                  Row(
                    children: [
                      AppChip(
                        label: isArabic ? 'المختارة (١–٢٠)' : 'Selected (1–20)',
                        isSelected: !_showAllFortyTwo,
                        onSelected: (val) {
                          if (val) setState(() => _showAllFortyTwo = false);
                        },
                      ),
                      const SizedBox(width: 8),
                      AppChip(
                        label: isArabic ? 'المجموعة الكاملة (١–٤٢)' : 'Full Forty-Two (1–42)',
                        isSelected: _showAllFortyTwo,
                        onSelected: (val) {
                          if (val) setState(() => _showAllFortyTwo = true);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
          ),
          if (items.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: AppStateWidget.empty(
                  message: isArabic ? 'لا توجد نتائج مطابقة للبحث' : 'No matching Hadith found',
                  icon: Icons.search_off_rounded,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
              sliver: SliverList.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final hadith = items[index];
                  final encEntry = encRepo.getByNawawiNumber(hadith.number);

                  return RepaintBoundary(
                    key: ValueKey(hadith.number),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _buildHadithCard(hadith, encEntry, context, isDark, isArabic),
                    ),
                  );
                },
              ),
            ),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.lg),
          ),
        ],
      ),
    );
  }

  Widget _buildHadithCard(
    HadithItem hadith,
    HadeethEncEntry? encEntry,
    BuildContext context,
    bool isDark,
    bool isArabic,
  ) {
    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppBadge(
                label: isArabic ? 'الحديث ${hadith.number}' : 'Hadith ${hadith.number}',
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
              AccessibleTapTarget(
                semanticLabel: isArabic ? 'نسخ نص الحديث' : 'Copy Hadith text',
                onTap: () async {
                  final String copyText;
                  if (hadith.englishText.isNotEmpty) {
                    copyText = '${hadith.arabicText}\n\n${hadith.englishText}\n\n[${hadith.attribution}]';
                  } else if (encEntry != null) {
                    copyText = '${hadith.arabicText}\n\n${encEntry.hadeeth}\n\n[${hadith.attribution} • Translation: HadeethEnc.com]';
                  } else {
                    copyText = '${hadith.arabicText}\n\n[${hadith.attribution}]';
                  }
                  await Clipboard.setData(
                    ClipboardData(text: copyText),
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isArabic ? 'تم نسخ الحديث إلى الحافظة' : 'Hadith copied to clipboard',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
                child: const Icon(Icons.copy_outlined, size: 18),
              ),
              const SizedBox(width: 8),
              AccessibleTapTarget(
                semanticLabel: isArabic ? 'تصميم بطاقة مشاركة' : 'Generate Share Card',
                onTap: () => context.push(
                  '/sharing',
                  extra: ShareCardPayload(
                    contentType: ShareContentType.hadith,
                    hadithNumber: hadith.number,
                    hadithItem: hadith,
                    arabicText: hadith.arabicText,
                    englishText: hadith.englishText.isNotEmpty
                        ? hadith.englishText
                        : (encEntry?.hadeeth ?? ''),
                    reference: hadith.englishText.isNotEmpty
                        ? hadith.attribution
                        : (encEntry != null ? '${hadith.attribution} • [Translation: HadeethEnc.com]' : hadith.attribution),
                    narratorArabic: 'الحديث ${hadith.number} • ${hadith.titleArabic}',
                    narratorEnglish: 'Hadith ${hadith.number} • ${hadith.titleEnglish}',
                  ),
                ),
                child: const Icon(Icons.palette_outlined, size: 18),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (isArabic) ...[
            Text(
              hadith.titleArabic,
              style: AppTypography.cardTitle(context).copyWith(
                fontWeight: FontWeight.bold,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 2),
            Text(
              hadith.titleEnglish,
              style: AppTypography.caption(context).copyWith(
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ] else ...[
            Text(
              hadith.titleEnglish,
              style: AppTypography.cardTitle(context).copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              hadith.titleArabic,
              style: AppTypography.caption(context).copyWith(
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
                fontWeight: FontWeight.w600,
              ),
              textDirection: TextDirection.rtl,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(
            hadith.arabicText,
            style: AppTypography.hadithArabic(context),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (hadith.englishText.isNotEmpty) ...[
            Text(
              hadith.englishText,
              style: AppTypography.bodyMedium(context).copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ] else if (encEntry != null && encEntry.hadeeth.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(
                  color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isArabic ? 'الترجمة الإنجليزية المعتمدة (HadeethEnc)' : 'Authorized English Translation (HadeethEnc)',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                      ),
                      if (encEntry.grade.isNotEmpty)
                        Text(
                          encEntry.grade,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    encEntry.hadeeth,
                    style: AppTypography.bodySmall(context).copyWith(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (encEntry != null) ...[
            AccessibleTapTarget(
              semanticLabel: isArabic
                  ? 'عرض الشرح والتخريج المعتمد من HadeethEnc للحديث ${hadith.number}'
                  : 'View verified commentary and takhrij from HadeethEnc for Hadith ${hadith.number}',
              onTap: () => HadeethEncDetailSheet.show(context, encEntry),
              child: Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  border: Border.all(
                    color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.menu_book_outlined,
                      size: 16,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isArabic
                            ? 'عرض الشرح والتخريج المعتمد (HadeethEnc)'
                            : 'View Verified Commentary & Takhrij (HadeethEnc)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                      ),
                    ),
                    Icon(
                      isArabic ? Icons.chevron_left : Icons.chevron_right,
                      size: 16,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                  ],
                ),
              ),
            ),
          ],
          Text(
            hadith.attribution,
            style: AppTypography.caption(context).copyWith(
              color: isDark ? AppColors.gold : AppColors.goldMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
