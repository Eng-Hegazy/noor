import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

class DhikrEntry {
  const DhikrEntry({
    required this.id,
    required this.arabicText,
    required this.transliteration,
    required this.translation,
    required this.targetCount,
    required this.attribution,
  });

  final String id;
  final String arabicText;
  final String transliteration;
  final String translation;
  final int targetCount;
  final String attribution;
}

/// The production Remembrance (Adhkar) hub screen.
///
/// Combines:
/// 1. Daily Adhkar sections (Morning, Evening, Post-Prayer, Sleep)
/// 2. Interactive per-dhikr completion counters
/// 3. Direct navigation to Digital Tasbeeh, Forty Hadith, and Islamic Calendar
class AdhkarHomeScreen extends StatefulWidget {
  const AdhkarHomeScreen({super.key});

  @override
  State<AdhkarHomeScreen> createState() => _AdhkarHomeScreenState();
}

class _AdhkarHomeScreenState extends State<AdhkarHomeScreen> {
  final Map<String, int> _counts = {};

  static const List<DhikrEntry> _morningAdhkar = [
    DhikrEntry(
      id: 'm1',
      arabicText: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ.',
      transliteration: "Asbahna wa-asbahal-mulku lillah, wal-hamdu lillah, la ilaha illallahu wahdahu la shareeka lah, lahul-mulku wa lahul-hamdu wa huwa 'ala kulli shay'in qadeer.",
      translation: 'We have entered upon the morning and the kingdom belongs to Allah, praise be to Allah. None has the right to be worshipped except Allah alone, without partner.',
      targetCount: 1,
      attribution: 'Sahih Muslim 2723 (Hisn al-Muslim)',
    ),
    DhikrEntry(
      id: 'm2',
      arabicText: 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ.',
      transliteration: 'Allahumma bika asbahna, wa bika amsayna, wa bika nahya, wa bika namoot, wa ilaykan-nushoor.',
      translation: 'O Allah, by You we enter the morning and by You we enter the evening, by You we live and by You we die, and to You is the final return.',
      targetCount: 1,
      attribution: 'Jami` at-Tirmidhi 3391 (Sahih)',
    ),
    DhikrEntry(
      id: 'm3',
      arabicText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ: عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ.',
      transliteration: "Subhan-Allahi wa bihamdihi: 'adada khalqihi, wa rida nafsihi, wa zinata 'arshihi, wa midada kalimatih.",
      translation: 'Glory is to Allah and praise is to Him: by the number of His creation, by His pleasure, by the weight of His Throne, and the ink of His words.',
      targetCount: 3,
      attribution: 'Sahih Muslim 2726 (Hisn al-Muslim)',
    ),
  ];

  static const List<DhikrEntry> _postPrayerAdhkar = [
    DhikrEntry(
      id: 'p1',
      arabicText: 'أَسْتَغْفِرُ اللَّهَ، أَسْتَغْفِرُ اللَّهَ، أَسْتَغْفِرُ اللَّهَ. اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.',
      transliteration: 'Astaghfirullah (x3). Allahumma Antas-Salamu wa minkas-salam, tabarakta ya Dhal-Jalali wal-Ikram.',
      translation: 'I ask Allah for forgiveness (three times). O Allah, You are Peace and from You comes peace. Blessed are You, O Owner of majesty and honor.',
      targetCount: 1,
      attribution: 'Sahih Muslim 591 (Hisn al-Muslim)',
    ),
    DhikrEntry(
      id: 'p2',
      arabicText: 'سُبْحَانَ اللَّهِ (٣٣)، الْحَمْدُ لِلَّهِ (٣٣)، اللَّهُ أَكْبَرُ (٣٣). لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ.',
      transliteration: 'SubhanAllah (33x), Alhamdulillah (33x), Allahu Akbar (33x). La ilaha illallahu wahdahu la shareeka lah...',
      translation: 'Glory be to Allah (33 times), Praise be to Allah (33 times), Allah is the Greatest (33 times). None has the right to be worshipped except Allah alone...',
      targetCount: 33,
      attribution: 'Sahih Muslim 597 (Hisn al-Muslim)',
    ),
  ];

  void _tapDhikr(DhikrEntry dhikr) {
    HapticFeedback.lightImpact();
    setState(() {
      final current = _counts[dhikr.id] ?? 0;
      if (current < dhikr.targetCount) {
        _counts[dhikr.id] = current + 1;
      }
    });
  }

  void _resetDhikr(DhikrEntry dhikr) {
    setState(() {
      _counts[dhikr.id] = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(l10n.navRemembrance),
        showSettings: true,
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Quick Feature Hub Row (Tasbeeh, Hadith, Calendar)
          Row(
            children: [
              Expanded(
                child: _buildQuickLinkCard(
                  context: context,
                  title: l10n.navTasbeeh,
                  icon: Icons.fingerprint,
                  path: '/tasbeeh',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _buildQuickLinkCard(
                  context: context,
                  title: l10n.navHadith,
                  icon: Icons.menu_book_outlined,
                  path: '/hadith',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _buildQuickLinkCard(
                  context: context,
                  title: isArabic ? 'التقويم' : 'Calendar',
                  icon: Icons.calendar_today_outlined,
                  path: '/calendar',
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Morning Adhkar Section
          Row(
            children: [
              Icon(
                Icons.wb_sunny_outlined,
                size: 20,
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                isArabic ? 'أذكار الصباح' : 'Morning Adhkar',
                style: AppTypography.cardTitle(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ..._morningAdhkar.map((d) => _buildDhikrCard(d, context, isDark)),

          const SizedBox(height: AppSpacing.lg),

          // Post-Prayer Adhkar Section
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 20,
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                isArabic ? 'أذكار بعد الصلاة' : 'After Prayer Adhkar',
                style: AppTypography.cardTitle(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ..._postPrayerAdhkar.map((d) => _buildDhikrCard(d, context, isDark)),

          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  Widget _buildQuickLinkCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required String path,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      onTap: () => context.push(path),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      child: Column(
        children: [
          Icon(
            icon,
            color: isDark ? AppColors.gold : AppColors.tealPrimary,
            size: 24,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            title,
            style: AppTypography.bodySmall(context).copyWith(
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDhikrCard(DhikrEntry dhikr, BuildContext context, bool isDark) {
    final currentCount = _counts[dhikr.id] ?? 0;
    final isCompleted = currentCount >= dhikr.targetCount;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        padding: AppSpacing.cardPadding,
        borderColor: isCompleted ? (isDark ? AppColors.gold : AppColors.tealPrimary) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              dhikr.arabicText,
              style: AppTypography.hadithArabic(context, fontSize: 17),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              dhikr.translation,
              style: AppTypography.bodySmall(context),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  dhikr.attribution,
                  style: AppTypography.caption(context).copyWith(
                    color: isDark ? AppColors.gold : AppColors.goldMuted,
                    fontSize: 10,
                  ),
                ),
                Row(
                  children: [
                    if (currentCount > 0)
                      AccessibleTapTarget(
                        semanticLabel: 'Reset count',
                        onTap: () => _resetDhikr(dhikr),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(Icons.refresh, size: 16),
                        ),
                      ),
                    AccessibleTapTarget(
                      semanticLabel: 'Count dhikr ($currentCount/${dhikr.targetCount})',
                      onTap: () => _tapDhikr(dhikr),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isCompleted
                              ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                              : (isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle),
                          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                          border: Border.all(
                            color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                          ),
                        ),
                        child: Text(
                          '$currentCount / ${dhikr.targetCount}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isCompleted
                                ? Colors.white
                                : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
