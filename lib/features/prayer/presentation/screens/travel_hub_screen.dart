import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/navigation/app_shell.dart';
import '../../../../core/providers/location_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../qibla/presentation/widgets/qibla_compass.dart';

/// Travel Hub screen offering offline traveler prayer rulings (Qasr & Jam'),
/// immediate Qibla direction, and verified Hisn al-Muslim travel supplications.
class TravelHubScreen extends ConsumerWidget {
  const TravelHubScreen({super.key});

  static const List<Map<String, String>> travelDuas = [
    {
      'titleAr': 'دعاء ركوب وسيلة السفر',
      'titleEn': 'Dua for Mounting / Boarding Vehicle',
      'arabic':
          'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَٰذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَىٰ رَبِّنَا لَمُنقَلِبُونَ. اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَٰذَا الْبِرَّ وَالتَّقْوَىٰ، وَمِنَ الْعَمَلِ مَا تَرْضَىٰ، اللَّهُمَّ هَوِّنْ عَلَيْنَا سَفَرَنَا هَٰذَا وَاطْوِ عَنَّا بُعْدَهُ، اللَّهُمَّ أَنْتَ الصَّاحِبُ فِي السَّفَرِ، وَالْخَلِيفَةُ فِي الأَهْلِ.',
      'transliteration':
          'Subhana-alladhi sakh-khara lana hadha wa ma kunna lahu muqrinin, wa inna ila Rabbina lamunqalibun. Allahumma inna nas\'aluka fi safarina hadha al-birra wat-taqwa...',
      'translation':
          'Glory to Him who has subjected this to us, and we could never have achieved it by our own efforts. And indeed, to our Lord we will return. O Allah, we ask You on this journey for goodness and piety, and deeds that please You. O Allah, ease this journey for us and shorten its distance. O Allah, You are the Companion on the journey and the Protector of the family. (Sahih Muslim 1342)',
      'source': 'صحيح مسلم (1342) • Sahih Muslim 1342',
    },
    {
      'titleAr': 'دعاء الرجوع من السفر',
      'titleEn': 'Dua upon Returning from Travel',
      'arabic': 'آيِبُونَ تَائِبُونَ عَابِدُونَ لِرَبِّنَا حَامِدُونَ.',
      'transliteration': 'Ayibun, ta\'ibun, \'abidun, li-Rabbina hamidun.',
      'translation':
          'Glory to Him who has subjected this to us, and we could never have achieved it by our own efforts. And indeed, to our Lord we will return. O Allah, we ask You on this journey for goodness and piety, and deeds that please You. O Allah, ease this journey for us and shorten its distance. O Allah, You are the Companion on the journey and the Protector of the family. (Sahih Muslim 1342)',
      'source': 'صحيح مسلم (1342) • Sahih Muslim 1342',
    },
    {
      'titleAr': 'دعاء المقيم للمسافر (توديع المسافر)',
      'titleEn': 'Resident\'s Farewell to Traveler',
      'arabic': 'أَسْتَوْدِعُ اللَّهَ دِينَكَ، وَأَمَانَتَكَ، وَخَوَاتِيمَ عَمَلِكَ.',
      'transliteration': 'Astawdi\'ullaha dinaka, wa amanataka, wa khawatima \'amalika.',
      'translation':
          'I entrust to Allah your religion, your trust, and the last of your deeds. (Sunan Abi Dawud 2600, Sahih)',
      'source': 'سنن أبي داود (2600) بسند صحيح • Sunan Abi Dawud 2600 (Sahih)',
    },
    {
      'titleAr': 'دعاء المسافر للمقيم',
      'titleEn': 'Traveler\'s Supplication for Resident',
      'arabic': 'أَسْتَوْدِعُكُمُ اللَّهَ الَّذِي لَا تَضِيعُ وَدَائِعُهُ.',
      'transliteration': 'Astawdi\'ukumullaha alladhi la tadi\'u wada\'i\'uh.',
      'translation':
          'I entrust you to Allah, whose trusts are never lost. (Sunan Ibn Majah 2825, Sahih)',
      'source': 'سنن ابن ماجه (2825) وصححه الألباني • Sunan Ibn Majah 2825 (Sahih)',
    },
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final location = ref.watch(userLocationProvider);

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(isArabic ? 'دليل المسافر والقبلة' : 'Traveler\'s Hub & Qibla'),
        showSettings: false,
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Current Status Banner
          AppCard(
            backgroundColor: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.1),
            borderColor: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.3),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(
                  Icons.flight_takeoff_outlined,
                  size: 24,
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? 'وضع السفر غير المتصل' : 'Offline Traveler Mode',
                        style: AppTypography.titleMedium(context).copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        location.isConfigured
                            ? '${location.localizedCity(isArabic)} (${location.timezoneId})'
                            : (isArabic ? 'الموقع غير محدد' : 'Location unconfigured'),
                        style: AppTypography.caption(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Qibla Compass for Travel
          if (location.isConfigured && location.latitude != null && location.longitude != null) ...[
            Text(
              isArabic ? 'اتجاه القبلة في موقعك الحالي' : 'Qibla Direction at Current Location',
              style: AppTypography.titleMedium(context).copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 320,
              child: QiblaCompass(
                latitude: location.latitude!,
                longitude: location.longitude!,
                locationAccuracyMeters: location.accuracyMeters,
                locationTimestamp: location.fixTimestamp,
                showDiagnostic: false,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          // Traveler Prayer Rulings (Fiqh)
          Text(
            isArabic ? 'أحكام صلاة المسافر (القصر والجمع)' : 'Traveler Prayer Rulings (Qasr & Jam\')',
            style: AppTypography.titleMedium(context).copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.2),
              ),
            ),
            child: Text(
              isArabic
                  ? 'تنبيه فقهي: هذه الأحكام ملخصة وفق معتمد جمهور الفقهاء للاسترشاد العام، وتوجد تفريعات وفروق فقهية معتبرة بين المذاهب الأربعة (الحنفي والمالكي والشافعي والحنبلي).'
                  : 'Fiqh Note: These guidelines summarize general majority jurisprudence for informational reference and do not replace formal rulings from specific legal schools (madhhabs).',
              style: TextStyle(
                fontSize: 11,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildRulingItem(
                  context: context,
                  isDark: isDark,
                  title: isArabic ? '١. قصر الصلاة الرباعية' : '1. Qasr (Shortening 4-Rak\'ah Prayers)',
                  body: isArabic
                      ? 'يقصر المسافر الصلاة الرباعية (الظهر والعصر والعشاء) إلى ركعتين. أما الفجر (ركعتان) والمغرب (ثلاث ركعات) فلا قصر فيهما إجماعاً.'
                      : 'A traveler shortens 4-rak\'ah prayers (Dhuhr, Asr, Isha) to 2 rak\'ahs. Fajr (2) and Maghrib (3) are never shortened.',
                ),
                const SizedBox(height: 10),
                _buildRulingItem(
                  context: context,
                  isDark: isDark,
                  title: isArabic ? '٢. الجمع بين الصلاتين' : '2. Jam\' (Combining Prayers)',
                  body: isArabic
                      ? 'يجوز للمسافر الجمع بين الظهر والعصر، وبين المغرب والعشاء؛ إما جمع تقديم في وقت الأولى، أو جمع تأخير في وقت الثانية بحسب الأيسر له.'
                      : 'A traveler may combine Dhuhr with Asr, and Maghrib with Isha, either earlier in the first prayer\'s time (Taqdim) or later in the second prayer\'s time (Ta\'khir).',
                ),
                const SizedBox(height: 10),
                _buildRulingItem(
                  context: context,
                  isDark: isDark,
                  title: isArabic ? '٣. المسح على الخفين أو الجوربين' : '3. Wiping over Socks / Khuff',
                  body: isArabic
                      ? 'يمسح المسافر ثلاثة أيام بلياليهن (٧٢ ساعة)، بخلاف المقيم الذي يمسح يوماً وليلة (٢٤ ساعة) من أول مسح بعد الحدث.'
                      : 'A traveler may wipe over socks or leather footwear for 3 days and nights (72 hours), compared to 1 day and night (24 hours) for a resident.',
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Verified Travel Supplications
          Text(
            isArabic ? 'أدعية السفر المأثورة من صحيح السنة النبوية' : 'Authentic Travel Supplications from the Sunnah',
            style: AppTypography.titleMedium(context).copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          ...travelDuas.map((dua) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            isArabic ? dua['titleAr']! : dua['titleEn']!,
                            style: AppTypography.titleMedium(context).copyWith(
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy_outlined, size: 18),
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(
                                text: '${dua['arabic']}\n\n${dua['translation']}\n[${dua['source']}]',
                              ),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isArabic ? 'تم نسخ الدعاء' : 'Dua copied'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      dua['arabic']!,
                      style: AppTypography.quranVerse(context, fontSize: 18),
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      dua['translation']!,
                      style: AppTypography.bodySmall(context),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      dua['source']!,
                      style: AppTypography.caption(context).copyWith(
                        fontSize: 11,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRulingItem({
    required BuildContext context,
    required bool isDark,
    required String title,
    required String body,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.bodyMedium(context).copyWith(
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.gold : AppColors.tealPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          body,
          style: AppTypography.caption(context).copyWith(fontSize: 12),
        ),
      ],
    );
  }
}
