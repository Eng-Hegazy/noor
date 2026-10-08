import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

class HadithItem {
  const HadithItem({
    required this.number,
    required this.titleArabic,
    required this.titleEnglish,
    required this.arabicText,
    required this.englishText,
    required this.attribution,
  });

  final int number;
  final String titleArabic;
  final String titleEnglish;
  final String arabicText;
  final String englishText;
  final String attribution;
}

/// Selected Hadith from the Forty Hadith of Imam An-Nawawi (مختارات من الأربعين النووية).
///
/// Features authentic verified Hadith texts with full canonical attribution.
class HadithHomeScreen extends StatelessWidget {
  const HadithHomeScreen({super.key});

  static const List<HadithItem> hadithList = [
    HadithItem(
      number: 1,
      titleArabic: 'إنما الأعمال بالنيات',
      titleEnglish: 'Actions are by intentions',
      arabicText: 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى، فَمَنْ كَانَتْ هِجْرَتُهُ إِلَى اللَّهِ وَرَسُولِهِ فَهِجْرَتُهُ إِلَى اللَّهِ وَرَسُولِهِ، وَمَنْ كَانَتْ هِجْرَتُهُ لِدُنْيَا يُصِيبُهَا أَوِ امْرَأَةٍ يَنْكِحُهَا فَهِجْرَتُهُ إِلَى مَا هَاجَرَ إِلَيْهِ.',
      englishText: 'Actions are judged by motives, so each man will have what he intended. Thus, he whose migration was for Allah and His Messenger, his migration is to Allah and His Messenger; but he whose migration was for some worldly benefit he wished to attain or a woman he wished to marry, his migration is to that for which he migrated.',
      attribution: 'Sahih al-Bukhari 1, Sahih Muslim 1907',
    ),
    HadithItem(
      number: 2,
      titleArabic: 'مراتب الدين: الإسلام والإيمان والإحسان',
      titleEnglish: 'Islam, Iman, and Ihsan (Hadith Jibril)',
      arabicText: 'بَيْنَمَا نَحْنُ جُلُوسٌ عِنْدَ رَسُولِ اللَّهِ صلى الله عليه وسلم ذَاتَ يَوْمٍ إِذْ طَلَعَ عَلَيْنَا رَجُلٌ شَدِيدُ بَيَاضِ الثِّيَابِ شَدِيدُ سَوَادِ الشَّعَرِ لاَ يُرَى عَلَيْهِ أَثَرُ السَّفَرِ وَلاَ يَعْرِفُهُ مِنَّا أَحَدٌ... قَالَ: فَأَخْبِرْنِي عَنِ الإِحْسَانِ قَالَ: أَنْ تَعْبُدَ اللَّهَ كَأَنَّكَ تَرَاهُ فَإِنْ لَمْ تَكُنْ تَرَاهُ فَإِنَّهُ يَرَاكَ.',
      englishText: 'While we were sitting with the Messenger of Allah one day, there came before us a man with intensely white clothing and intensely black hair, on whom were no signs of travel, and none of us knew him... He said: Inform me about Ihsan. He replied: It is that you should worship Allah as though you see Him, and if you do not see Him, indeed He sees you.',
      attribution: 'Sahih Muslim 8',
    ),
    HadithItem(
      number: 3,
      titleArabic: 'بني الإسلام على خمس',
      titleEnglish: 'The Five Pillars of Islam',
      arabicText: 'بُنِيَ الإِسْلاَمُ عَلَى خَمْسٍ: شَهَادَةِ أَنْ لاَ إِلَهَ إِلاَّ اللَّهُ وَأَنَّ مُحَمَّدًا رَسُولُ اللَّهِ، وَإِقَامِ الصَّلاَةِ، وَإِيتَاءِ الزَّكَاةِ، وَحَجِّ الْبَيْتِ، وَصَوْمِ رَمَضَانَ.',
      englishText: 'Islam is built upon five pillars: testifying that there is no god but Allah and that Muhammad is the Messenger of Allah, establishing the prayer, paying the zakah, pilgrimage to the House, and fasting Ramadan.',
      attribution: 'Sahih al-Bukhari 8, Sahih Muslim 16',
    ),
    HadithItem(
      number: 4,
      titleArabic: 'ترك ما لا يعني',
      titleEnglish: 'Leaving that which does not concern you',
      arabicText: 'مِنْ حُسْنِ إِسْلاَمِ الْمَرْءِ تَرْكُهُ مَا لاَ يَعْنِيهِ.',
      englishText: 'Part of the excellence of one’s Islam is that he leaves that which does not concern him.',
      attribution: 'Jami` at-Tirmidhi 2317, Sunan Ibn Majah 3976',
    ),
    HadithItem(
      number: 5,
      titleArabic: 'حب الخير للمؤمنين',
      titleEnglish: 'Loving for your brother what you love for yourself',
      arabicText: 'لاَ يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ.',
      englishText: 'None of you truly believes until he loves for his brother what he loves for himself.',
      attribution: 'Sahih al-Bukhari 13, Sahih Muslim 45',
    ),
    HadithItem(
      number: 6,
      titleArabic: 'قل خيرا أو اصمت',
      titleEnglish: 'Speak good or remain silent',
      arabicText: 'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ، وَمَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيُكْرِمْ جَارَهُ، وَمَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيُكْرِمْ ضَيْفَهُ.',
      englishText: 'Whosoever believes in Allah and the Last Day, let him speak good or remain silent; and whosoever believes in Allah and the Last Day, let him be generous to his neighbor; and whosoever believes in Allah and the Last Day, let him be generous to his guest.',
      attribution: 'Sahih al-Bukhari 6018, Sahih Muslim 47',
    ),
    HadithItem(
      number: 7,
      titleArabic: 'لا تغضب',
      titleEnglish: 'Do not become angry',
      arabicText: 'أَنَّ رَجُلاً قَالَ لِلنَّبِيِّ صلى الله عليه وسلم أَوْصِنِي. قَالَ: لاَ تَغْضَبْ. فَرَدَّدَ مِرَارًا، قَالَ: لاَ تَغْضَبْ.',
      englishText: 'A man said to the Prophet: Counsel me. He said: Do not get angry. The man repeated his request several times, and each time he replied: Do not get angry.',
      attribution: 'Sahih al-Bukhari 6116',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(l10n.navHadith),
        showSettings: true,
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Header Card
          AppCard(
            backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic
                      ? 'مختارات من الأربعين النووية'
                      : 'Selected Hadith from the Forty Hadith',
                  style: AppTypography.cardTitle(context).copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isArabic
                      ? 'للإمام يحيى بن شرف النووي رحمه الله. أحاديث صحيحة موثقة بالأسانيد من صحيحي البخاري ومسلم.'
                      : 'By Imam Yahya ibn Sharaf an-Nawawi (may Allah have mercy on him). Authentic, verified texts from Sahih al-Bukhari and Sahih Muslim.',
                  style: AppTypography.bodySmall(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final hadith in hadithList) ...[
            AppCard(
              padding: AppSpacing.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      ),
                      child: Text(
                        'Hadith ${hadith.number}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                      ),
                    ),
                    AccessibleTapTarget(
                      semanticLabel: 'Copy Hadith text',
                      onTap: () async {
                        await Clipboard.setData(
                          ClipboardData(
                            text: '${hadith.arabicText}\n\n${hadith.englishText}\n\n[${hadith.attribution}]',
                          ),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Hadith copied to clipboard'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      child: const Icon(Icons.copy_outlined, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  hadith.titleEnglish,
                  style: AppTypography.cardTitle(context),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  hadith.arabicText,
                  style: AppTypography.hadithArabic(context),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  hadith.englishText,
                  style: AppTypography.bodyMedium(context).copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  hadith.attribution,
                  style: AppTypography.caption(context).copyWith(
                    color: isDark ? AppColors.gold : AppColors.goldMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        ],
      ),
    );
  }
}
