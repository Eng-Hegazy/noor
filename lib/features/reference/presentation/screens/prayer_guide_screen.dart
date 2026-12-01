import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

class PrayerGuideScreen extends StatefulWidget {
  const PrayerGuideScreen({super.key});

  @override
  State<PrayerGuideScreen> createState() => _PrayerGuideScreenState();
}

class _PrayerGuideScreenState extends State<PrayerGuideScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'دليل صفة الوضوء والصلاة' : 'Wudu & Prayer Guide'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: isDark ? AppColors.gold : AppColors.tealPrimary,
          labelColor: isDark ? AppColors.gold : AppColors.tealPrimary,
          unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          tabs: [
            Tab(
              icon: const Icon(Icons.water_drop_outlined, size: 20),
              text: isArabic ? 'صفة الوضوء' : 'How to do Wudu',
            ),
            Tab(
              icon: const Icon(Icons.accessibility_new, size: 20),
              text: isArabic ? 'صفة الصلاة' : 'How to Pray',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildWuduTab(context, isArabic, isDark),
          _buildSalahTab(context, isArabic, isDark),
        ],
      ),
    );
  }

  Widget _buildWuduTab(BuildContext context, bool isArabic, bool isDark) {
    final steps = [
      (
        step: 1,
        titleAr: 'النية والتسمية',
        titleEn: 'Intention (Niyyah) & Basmala',
        isFard: false,
        descAr: 'ينوي الطهارة بقلبه دون تلفظ باللسان، ثم يقول: «بِسْمِ اللَّهِ».',
        descEn: 'Make the intention in the heart for purification, then say: "Bismillah".',
        hadithAr: 'رواه أبو داود (101) والترمذي (25) وصححه الألباني.',
        hadithEn: 'Abu Dawood 101, Tirmidhi 25 (Sahih).',
      ),
      (
        step: 2,
        titleAr: 'غسل الكفين ثلاثاً',
        titleEn: 'Washing both hands 3 times',
        isFard: false,
        descAr: 'غسل الكفين ثلاث مرات مع تخليل الأصابع بالماء الطهور.',
        descEn: 'Wash hands up to the wrists three times, rubbing between fingers.',
        hadithAr: 'صحيح البخاري (159) ومسلم (226) من حديث عثمان رضي الله عنه.',
        hadithEn: 'Sahih al-Bukhari 159, Sahih Muslim 226 from Uthman (ra).',
      ),
      (
        step: 3,
        titleAr: 'المضمضة والاستنشاق ثلاثاً',
        titleEn: 'Rinsing mouth and nose 3 times',
        isFard: true,
        descAr: 'يتمضمض ويستنشق بيمينه ثلاث مرات بغرفة أو غرفات، ثم يستنثر بشماله.',
        descEn: 'Rinse mouth and sniff water into nostrils with right hand 3 times, blowing out with left hand.',
        hadithAr: 'صحيح البخاري (191) ومسلم (235).',
        hadithEn: 'Sahih al-Bukhari 191, Sahih Muslim 235.',
      ),
      (
        step: 4,
        titleAr: 'غسل الوجه ثلاثاً',
        titleEn: 'Washing the entire face 3 times',
        isFard: true,
        descAr: 'غسل كامل الوجه من منابت شعر الرأس إلى أسفل اللحية طولاً، ومن الأذن إلى الأذن عرضاً.',
        descEn: 'Wash the entire face from hairline to bottom of chin, and ear to ear.',
        hadithAr: 'قوله تعالى: ﴿فَاغْسِلُوا وُجُوهَكُمْ﴾ [المائدة: 6]، وصحيح البخاري (159).',
        hadithEn: 'Quran 5:6, Sahih al-Bukhari 159.',
      ),
      (
        step: 5,
        titleAr: 'غسل اليدين إلى المرفقين ثلاثاً',
        titleEn: 'Washing arms including elbows 3 times',
        isFard: true,
        descAr: 'يبدأ باليد اليمنى من أطراف الأصابع مع المرفق ثلاثاً، ثم اليد اليسرى كذلك.',
        descEn: 'Wash right arm from fingertips including elbow 3 times, then the left arm similarly.',
        hadithAr: 'صحيح البخاري (159) ومسلم (226).',
        hadithEn: 'Sahih al-Bukhari 159, Sahih Muslim 226.',
      ),
      (
        step: 6,
        titleAr: 'مسح الرأس والأذنين مرة واحدة',
        titleEn: 'Wiping head and ears once',
        isFard: true,
        descAr: 'يمسح رأسه بيديه مبتدئاً بمقدم رأسه إلى قفاه ثم يردهما، ويمسح باطن أذنيه بسبابتيه وظاهرهما بإبهاميه.',
        descEn: 'Wipe wet hands over head from front to back and return, then wipe inner and outer ears.',
        hadithAr: 'صحيح البخاري (185) ومسلم (235) من حديث عبد الله بن زيد رضي الله عنه.',
        hadithEn: 'Sahih al-Bukhari 185, Sahih Muslim 235 from Abdullah ibn Zayd (ra).',
      ),
      (
        step: 7,
        titleAr: 'غسل الرجلين مع الكعبين ثلاثاً',
        titleEn: 'Washing feet including ankles 3 times',
        isFard: true,
        descAr: 'يغسل رجله اليمنى مع الكعبين ثلاثاً مع تخليل أصابعه، ثم رجله اليسرى كذلك.',
        descEn: 'Wash right foot thoroughly including ankles 3 times, rubbing between toes, then left foot.',
        hadithAr: 'صحيح البخاري (160) ومسلم (226). وقال ﷺ: «وَيْلٌ لِلأَعْقَابِ مِنَ النَّارِ».',
        hadithEn: 'Sahih al-Bukhari 160, Muslim 226. The Prophet said: "Woe to heels from Hellfire".',
      ),
      (
        step: 8,
        titleAr: 'الدعاء المأثور بعد الفراغ من الوضوء',
        titleEn: 'Authentic Dua after finishing Wudu',
        isFard: false,
        descAr: '«أَشْهَدُ أَنْ لاَ إِلَـٰهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ. اللَّهُمَّ اجْعَلْنِي مِنَ التَّوَّابِينَ، وَاجْعَلْنِي مِنَ الْمُتَطَهِّرِينَ».',
        descEn: '"I bear witness that none has the right to be worshipped but Allah alone, and Muhammad is His slave and Messenger. O Allah, make me of the repentant and of the purified."',
        hadithAr: 'صحيح مسلم (234) وسنن الترمذي (55) وصححه الألباني.',
        hadithEn: 'Sahih Muslim 234, Jami at-Tirmidhi 55 (Sahih).',
      ),
    ];

    return ListView.builder(
      padding: AppSpacing.screenPadding,
      itemCount: steps.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                isArabic
                    ? 'تنبيه فقهي وتعليمي: هذا الدليل تلخيص استرشادي لصفة الطهارة والصلاة وفق هدي السنة النبوية، وتوجد تفريعات وفروق فقهية معتبرة بين المذاهب الأربعة (الحنفي والمالكي والشافعي والحنبلي) في تصنيف الفرائض والسنن. '
                    : 'Fiqh & Educational Notice: This guide provides an illustrative reference based on prophetic Sunnah. Legitimate juristic variations exist across the four Sunni legal schools (Hanafi, Maliki, Shafi\'i, Hanbali) regarding obligations and recommended acts. ',
                style: TextStyle(
                  fontSize: 11,
                  height: 1.4,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
            ),
          );
        }
        final s = steps[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: AppCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: (isDark ? AppColors.gold : AppColors.tealPrimary)
                              .withValues(alpha: 0.15),
                          child: Text(
                            '${s.step}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isArabic ? s.titleAr : s.titleEn,
                          style: AppTypography.cardTitle(context),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: (isDark ? AppColors.gold : AppColors.tealPrimary)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isArabic ? 'هدي نبوي' : 'Prophetic Sunnah',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  isArabic ? s.descAr : s.descEn,
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 14,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        isArabic ? s.hadithAr : s.hadithEn,
                        style: AppTypography.caption(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSalahTab(BuildContext context, bool isArabic, bool isDark) {
    final steps = [
      (
        step: 1,
        titleAr: 'استقبال القبلة وتكبيرة الإحرام',
        titleEn: 'Facing Qibla & Takbirat al-Ihram',
        descAr: 'يقف مستقبلاً الكعبة ببدنه وينوي الصلاة بقلبه، ثم يرفع يديه حذو منكبيه أو أذنيه قائلاً: «اللَّهُ أَكْبَرُ».',
        descEn: 'Stand facing the Qibla with intention in the heart, raise hands level with shoulders or ears and say: "Allahu Akbar".',
        evidenceAr: '«صَلُّوا كَمَا رَأَيْتُمُونِي أُصَلِّي» (صحيح البخاري 631).',
        evidenceEn: '"Pray as you have seen me praying" (Sahih al-Bukhari 631).',
      ),
      (
        step: 2,
        titleAr: 'وضع اليدين ودعاء الاستفتاح',
        titleEn: 'Placing hands on chest & Opening Dua',
        descAr: 'يضع كفه اليمنى على ظهر كفه اليسرى والرسغ على صدره، ثم يقول سراً:\n«سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ، وَتَبَارَكَ اسْمُكَ، وَتَعَالَى جَدُّكَ، وَلاَ إِلَـٰهَ غَيْرُكَ».',
        descEn: 'Place right hand over left wrist on chest, then recite silently: "Subhanaka Allahumma wa bihamdika, wa tabaraka ismuka, wa ta\'ala jadduka, wa la ilaha ghayruk".',
        evidenceAr: 'صحيح مسلم (399) وسنن أبي داود (776).',
        evidenceEn: 'Sahih Muslim 399, Sunan Abi Dawood 776.',
      ),
      (
        step: 3,
        titleAr: 'الاستعاذة وقراءة الفاتحة وسورة',
        titleEn: 'Reciting Al-Fatiha & an additional Surah',
        descAr: 'يستعيذ بالله من الشيطان الرجيم ويبسمل، ثم يقرأ الفاتحة مرتبة (وهي ركن في كل ركعة)، ثم يقرأ ما تيسر من القرآن في الركعتين الأوليين.',
        descEn: 'Seek refuge from Satan, say Basmala, recite Surah Al-Fatiha (pillar of every unit), then an additional portion in the first two units.',
        evidenceAr: '«لاَ صَلاَةَ لِمَنْ لَمْ يَقْرَأْ بِفَاتِحَةِ الْكِتَابِ» (صحيح البخاري 756، مسلم 394).',
        evidenceEn: '"No prayer is valid for the one who does not recite Fatiha" (Bukhari 756, Muslim 394).',
      ),
      (
        step: 4,
        titleAr: 'الركوع والتعظيم',
        titleEn: 'Ruku (Bowing) & Glorification',
        descAr: 'يكبر رافعاً يديه ثم يركع مستوياً ظهره واضعاً كفيه على ركبتيه مفرجتي الأصابع، ويقول ثلاثاً:\n«سُبْحَانَ رَبِّيَ الْعَظِيمِ».',
        descEn: 'Say Allahu Akbar raising hands, bow with straight back and hands grasping knees, saying 3 times: "Subhana Rabbiyal-Azeem".',
        evidenceAr: 'صحيح مسلم (772) وسنن أبي داود (869).',
        evidenceEn: 'Sahih Muslim 772, Sunan Abi Dawood 869.',
      ),
      (
        step: 5,
        titleAr: 'الرفع من الركوع والاعتدال',
        titleEn: 'Rising from Ruku & Standing upright',
        descAr: 'يرفع رأسه قائلاً: «سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ» للإمام والمنفرد، فإذا استتم قائماً قال الجميع:\n«رَبَّنَا وَلَكَ الْحَمْدُ، حَمْدًا كَثِيرًا طَيِّبًا مُبَارَكًا فِيهِ».',
        descEn: 'Rise saying "Sami\'a Allahu liman hamidah", then standing upright say: "Rabbana wa lakal-hamd, hamdan katheeran tayyiban mubaarakan feeh".',
        evidenceAr: 'صحيح البخاري (795) ومسلم (392).',
        evidenceEn: 'Sahih al-Bukhari 795, Sahih Muslim 392.',
      ),
      (
        step: 6,
        titleAr: 'السجود على الأعضاء السبعة',
        titleEn: 'Sujood (Prostration) on 7 bones',
        descAr: 'يهوي مكبراً ويسجد على 7 أعضاء: الجبهة والأنف، والكفين، والركبتين، وأطراف القدمين، ويقول ثلاثاً:\n«سُبْحَانَ رَبِّيَ الأَعْلَى».',
        descEn: 'Drop down saying Allahu Akbar on 7 bones: forehead & nose, two palms, two knees, and toes facing Qibla. Say 3 times: "Subhana Rabbiyal-A\'la".',
        evidenceAr: '«أُمِرْتُ أَنْ أَسْجُدَ عَلَى سَبْعَةِ أَعْظُمٍ» (صحيح البخاري 812، مسلم 490).',
        evidenceEn: '"I have been commanded to prostrate on seven bones" (Bukhari 812, Muslim 490).',
      ),
      (
        step: 7,
        titleAr: 'الجلوس بين السجدتين',
        titleEn: 'Sitting between the two prostrations',
        descAr: 'يرفع رأسه مكبراً ويجلس مفترشاً رجله اليسرى ناصباً رجله اليمنى، ويقول:\n«رَبِّ اغْفِرْ لِي، رَبِّ اغْفِرْ لِي». ثم يسجد السجدة الثانية كالاولى.',
        descEn: 'Rise saying Allahu Akbar, sit on left foot with right foot upright, saying: "Rabbighfir lee, Rabbighfir lee". Then perform 2nd Sujood similarly.',
        evidenceAr: 'سنن أبي داود (874) وصحيح البخاري (828).',
        evidenceEn: 'Sunan Abi Dawood 874, Sahih al-Bukhari 828.',
      ),
      (
        step: 8,
        titleAr: 'التشهد الأول والتشهد الأخير',
        titleEn: 'Tashahhud (Ibn Mas\'ud text)',
        descAr: 'يجلس للتشهد ويشير بسبابته ويقول:\n«التَّحِيَّاتُ لِلَّهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، السَّلاَمُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ، السَّلاَمُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ، أَشْهَدُ أَنْ لاَ إِلَـٰهَ إِلاَّ اللَّهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ».',
        descEn: 'Recite the canonical Tashahhud pointing the index finger: "At-tahiyyatu lillahi was-salawatu wat-tayyibat..."',
        evidenceAr: 'متفق عليه: صحيح البخاري (831) وصحيح مسلم (402).',
        evidenceEn: 'Agreed upon: Sahih al-Bukhari 831, Sahih Muslim 402.',
      ),
      (
        step: 9,
        titleAr: 'الصلاة الإبراهيمية والدعاء قبل السلام',
        titleEn: 'Salawat Ibrahimiyyah & Dua before Tasleem',
        descAr: '«اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ...».',
        descEn: '"Allahumma salli \'ala Muhammadin wa \'ala aali Muhammadin kama sallayta \'ala Ibraheema..."',
        evidenceAr: 'متفق عليه: صحيح البخاري (3370) ومسلم (405).',
        evidenceEn: 'Sahih al-Bukhari 3370, Sahih Muslim 405.',
      ),
      (
        step: 10,
        titleAr: 'التسليم وإنهاء الصلاة',
        titleEn: 'Tasleem (Concluding the Prayer)',
        descAr: 'يلتفت عن يمينه قائلاً: «السَّلاَمُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ»، ثم عن يساره قائلاً: «السَّلاَمُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ».',
        descEn: 'Turn head right saying: "As-Salaamu \'Alaykum wa Rahmatullah", then turn left saying the same.',
        evidenceAr: 'صحيح مسلم (582) وسنن أبي داود (996).',
        evidenceEn: 'Sahih Muslim 582, Sunan Abi Dawood 996.',
      ),
    ];

    return ListView.builder(
      padding: AppSpacing.screenPadding,
      itemCount: steps.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                isArabic
                    ? 'تنبيه فقهي وتعليمي: صفة الصلاة المعروضة هنا تلخيص تعليمي مستمد من الأحاديث الثابتة في هدي النبي ﷺ، مع مراعاة أن هيئات ومستحبات الصلاة تشتمل على سعة وتنوع مشروع بين فقهاء المذاهب الإسلامية. '
                    : 'Fiqh & Educational Notice: The prayer guide represents an instructional summary derived from authentic prophetic Hadiths. Legitimate variations in postures and supplications exist across Islamic legal schools. ',
                style: TextStyle(
                  fontSize: 11,
                  height: 1.4,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
            ),
          );
        }
        final s = steps[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: AppCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: (isDark ? AppColors.gold : AppColors.tealPrimary)
                          .withValues(alpha: 0.15),
                      child: Text(
                        '${s.step}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isArabic ? s.titleAr : s.titleEn,
                        style: AppTypography.cardTitle(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  isArabic ? s.descAr : s.descEn,
                  style: const TextStyle(fontSize: 14, height: 1.55),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.menu_book,
                      size: 14,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        isArabic ? s.evidenceAr : s.evidenceEn,
                        style: AppTypography.caption(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
