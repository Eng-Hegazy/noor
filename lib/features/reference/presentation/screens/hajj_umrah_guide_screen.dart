import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

class HajjUmrahStep {
  final String id;
  final String titleAr;
  final String titleEn;
  final String summaryAr;
  final String summaryEn;
  final List<String> detailsAr;
  final List<String> detailsEn;
  final String? duaAr;
  final String? duaReferenceAr;
  final String? hadithReference;

  const HajjUmrahStep({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.summaryAr,
    required this.summaryEn,
    required this.detailsAr,
    required this.detailsEn,
    this.duaAr,
    this.duaReferenceAr,
    this.hadithReference,
  });
}

class HajjUmrahGuideScreen extends StatefulWidget {
  const HajjUmrahGuideScreen({super.key});

  @override
  State<HajjUmrahGuideScreen> createState() => _HajjUmrahGuideScreenState();
}

class _HajjUmrahGuideScreenState extends State<HajjUmrahGuideScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Set<String> _completedStepIds = {};
  bool _isLoading = true;

  static const List<HajjUmrahStep> _umrahSteps = [
    HajjUmrahStep(
      id: 'umrah_1_ihram',
      titleAr: '١. الإحرام والتلبية من الميقات',
      titleEn: '1. Ihram & Talbiyah from Miqat',
      summaryAr: 'الاغتسال والتطيب في البدن ولبس إزار ورداء أبيضين والتلفظ بنية العمرة.',
      summaryEn: 'Performing Ghusl, perfuming the body, wearing two white unstitched cloths, and uttering the intention for Umrah.',
      detailsAr: [
        'يستحب الاغتسال والتنظف والتطيب في البدن (وليس في ملابس الإحرام).',
        'لبس ثياب الإحرام للرجل (إزار ورداء أبيضين نظيفين غير مخيطين ونعلين)، وتلبس المرأة ملابسها الساترة المعتادة من غير نقاب ولا قفازين.',
        'ينوي المسلم الدخول في النسك عند محاذاة الميقات قائلاً: "لَبَّيْكَ عُمْرَةً".',
        'الاستمرار في التلبية بصوت مرتفع للرجل ومسموع للمرأة حتى بدء الطواف.',
      ],
      detailsEn: [
        'Perform Ghusl, clip nails, and apply fragrance to the body (not on Ihram garments).',
        'Men wear two seamless white sheets and sandals. Women wear modest normal clothing without face veil (Niqab) or gloves.',
        'Make intention when parallel to the Miqat: "Labbayk Allahumma Umrah".',
        'Continuously chant the Talbiyah until commencing Tawaf.',
      ],
      duaAr: 'لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ، لَبَّيْكَ لاَ شَرِيكَ لَكَ لَبَّيْكَ، إِنَّ الْحَمْدَ وَالنِّعْمَةَ لَكَ وَالْمُلْكَ، لاَ شَرِيكَ لَكَ',
      duaReferenceAr: 'صحيح البخاري (١٥٤٩) وصحيح مسلم (١١٨٤)',
      hadithReference: 'Sahih al-Bukhari 1549, Sahih Muslim 1184',
    ),
    HajjUmrahStep(
      id: 'umrah_2_tawaf',
      titleAr: '٢. طواف العمرة (٧ أشواط)',
      titleEn: '2. Tawaf al-Umrah (7 Rounds)',
      summaryAr: 'الطواف سبعة أشواط حول الكعبة المشرفة بدءاً وانتهاءً بالحجر الأسود.',
      summaryEn: 'Circumambulating the Kaaba 7 times counter-clockwise, beginning and ending at the Black Stone.',
      detailsAr: [
        'يشترط الطهارة والوضوء للطواف.',
        'يسن للرجل في طواف القدوم والعمرة: الاضطباع (كشف الكتف الأيمن) والرمل (الإسراع في المشي مع مقاربة الخطا) في الأشواط الثلاثة الأولى.',
        'استقبال الحجر الأسود واستلامه وتقبيله إن تيسر دون إيذاء، أو الإشارة إليه باليد اليمنى قائلاً: "الله أكبر".',
        'الطواف سبعة أشواط جاعلاً الكعبة عن يساره، ويستحب استلام الركن اليماني بيده اليمنى دون تقبيل.',
        'بعد الفراغ، يغطي كتفه الأيمن ويصلي ركعتين خلف مقام إبراهيم (أو في أي مكان من الحرم) يقرأ فيهما بالكافرون والإخلاص، ثم يشرب من زمزم.',
      ],
      detailsEn: [
        'Ritual purity (Wudu) is required for Tawaf.',
        'Men uncover right shoulder (Idtiba) and do a brisk walk (Raml) in the first 3 rounds.',
        'Touch and kiss the Black Stone if possible without pushing, or point right hand and say "Allahu Akbar".',
        'Touch the Yemeni Corner with right hand without kissing.',
        'Pray two Rakaat behind Maqam Ibrahim reciting Surah Al-Kafirun and Al-Ikhlas, then drink Zamzam.',
      ],
      duaAr: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
      duaReferenceAr: 'سنة مأثورة بين الركن اليماني والحجر الأسود - سنن أبي داود (١٨٩٢) بإسناد حسن',
      hadithReference: 'Sunan Abi Dawood 1892',
    ),
    HajjUmrahStep(
      id: 'umrah_3_sai',
      titleAr: '٣. السعي بين الصفا والمروة (٧ أشواط)',
      titleEn: '3. Sa\'i between Safa and Marwah (7 Circuits)',
      summaryAr: 'السعي سبعة أشواط يبدأ من الصفا وينتهي عند المروة.',
      summaryEn: 'Walking 7 circuits starting at mount Safa and concluding at mount Marwah.',
      detailsAr: [
        'الصعود إلى الصفا وقراءة: {إِنَّ الصَّفَا وَالْمَرْوَةَ مِن شَعَائِرِ اللَّهِ...}، ثم التوجه للكعبة والتكبير والتهليل ثلاثاً مع الدعاء.',
        'النزول والتوجه نحو المروة، ويسن للرجال الإسراع والهرولة بين العلمين الأخضرين.',
        'الوصول إلى المروة يعد شوطاً واحداً، ويقف عليها ويدعو كما فعل على الصفا.',
        'السعي سبعة أشواط: الذهاب من الصفا إلى المروة شوط، والعودة إلى الصفا شوط آخر، فينتهي الشوط السابع عند المروة.',
      ],
      detailsEn: [
        'Ascend Safa, recite Ayah [Al-Baqarah 2:158], face the Qiblah, praise Allah, and supplicate.',
        'Descend towards Marwah. Men run moderately between the two green light markers.',
        'Arrival at Marwah marks 1 lap. Supplicate facing the Qiblah as on Safa.',
        '7 laps total: Safa to Marwah is 1, Marwah to Safa is 2; the 7th ends at Marwah.',
      ],
      duaAr: 'لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ، أَنْجَزَ وَعْدَهُ، وَنَصَرَ عَبْدَهُ، وَهَزَمَ الأَحْزَابَ وَحْدَهُ',
      duaReferenceAr: 'دعاء الصفا والمروة - صحيح مسلم (١٢١٨)',
      hadithReference: 'Sahih Muslim 1218',
    ),
    HajjUmrahStep(
      id: 'umrah_4_tahallul',
      titleAr: '٤. الحلق أو التقصير والتحلل',
      titleEn: '4. Shaving or Trimming (Tahallul)',
      summaryAr: 'حلق جميع الرأس أو تقصيره للرجل، وتقصير قدر أنملة للمرأة، وبه تتم العمرة.',
      summaryEn: 'Shaving or trimming hair for men, and cutting a fingertip length for women, concluding the Umrah.',
      detailsAr: [
        'الحلق للرجل أفضل لدعاء النبي ﷺ للمحلقين ثلاثاً وللمقصرين واحدة.',
        'يجب تعميم شعر الرأس في الحلق أو التقصير ولا يجزئ أخذ خصلة يسيرة.',
        'المرأة تقصر من أطراف شعرها قدر أنملة (حوالي ٢ سم).',
        'بذلك يتم التحلل الكامل من العمرة وتباح جميع محظورات الإحرام.',
      ],
      detailsEn: [
        'Shaving the entire head is superior for men as the Prophet ﷺ prayed three times for those who shave and once for those who trim.',
        'Hair cutting must cover the whole head evenly.',
        'Women gather their hair and cut approximately one fingertip length (~2 cm).',
        'With this, the Umrah is complete and all Ihram restrictions are lifted.',
      ],
      duaAr: 'الْحَمْدُ لِلَّهِ الَّذِي بِنِعْمَتِهِ تَتِمُّ الصَّالِحَاتُ',
      duaReferenceAr: 'سنن ابن ماجه (٣٨٠٣)',
      hadithReference: 'Sunan Ibn Majah 3803',
    ),
  ];

  static const List<HajjUmrahStep> _hajjSteps = [
    HajjUmrahStep(
      id: 'hajj_1_tarwiyah',
      titleAr: '١. يوم التروية (٨ ذو الحجة) - المبيت بمنى',
      titleEn: '1. Day of Tarwiyah (8 Dhul-Hijjah) - Mina',
      summaryAr: 'الإحرام بالحج صباحاً والتوجه إلى منى للمبيت وصلوات الظهر والعصر والمغرب والعشاء وفجر التاسع قصرًا بلا جمع.',
      summaryEn: 'Assuming Ihram from Makkah, proceeding to Mina, and praying five prayers shortened without combining.',
      detailsAr: [
        'يحرم الحاج بالحج ضحى يوم ٨ ذو الحجة من مكانه بمكة قائلاً: "لَبَّيْكَ حَجّاً".',
        'الخروج إلى منى، وأداء صلوات الظهر والعصر والمغرب والعشاء وفجر يوم عرفة قصراً للرباعية في أوقاتها بلا جمع.',
        'المبيت بمنى ليلة التاسع من سنن الحج المؤكدة.',
      ],
      detailsEn: [
        'Enter Ihram for Hajj in the morning from where you stay in Makkah saying: "Labbayk Hajjan".',
        'Proceed to Mina and pray Dhuhr, Asr, Maghrib, Isha, and Fajr shortened to two Rakaat (for 4-rakaat prayers) at their stated times without combining.',
        'Staying overnight in Mina on the 8th is an established Sunnah.',
      ],
      duaAr: 'لَبَّيْكَ اللَّهُمَّ حَجّاً',
      duaReferenceAr: 'صحيح مسلم (١٢١٨)',
      hadithReference: 'Sahih Muslim 1218',
    ),
    HajjUmrahStep(
      id: 'hajj_2_arafah',
      titleAr: '٢. يوم عرفة (٩ ذو الحجة) - ركن الحج الأعظم',
      titleEn: '2. Day of Arafah (9 Dhul-Hijjah) - Greatest Pillar',
      summaryAr: 'الوقوف بعرفة بعد الزوال وصلاة الظهر والعصر جمعاً وقصراً والتضرع بالدعاء حتى غروب الشمس.',
      summaryEn: 'Standing at Arafah from Zawal, combining Dhuhr & Asr, and continuous supplication until sunset.',
      detailsAr: [
        'التوجه إلى عرفة بعد شروق شمس يوم التاسع.',
        'سماع خطبة عرفة وأداء صلاتي الظهر والعصر جمع تقديم وقصراً بأذان وإقامتين في مسجد نمرة أو بمخيمات عرفة.',
        'الوقوف بعرفة والتفرغ التام للذكر والدعاء والتضرع واستقبال القبلة ورفع اليدين حتى غروب الشمس.',
        'قال رسول الله ﷺ: «الْحَجُّ عَرَفَةُ». ويحرم الخروج من عرفة قبل مغيب الشمس لمن وقف نهاراً.',
      ],
      detailsEn: [
        'Head to Arafah after sunrise on the 9th.',
        'Listen to the Khutbah and pray Dhuhr and Asr combined and shortened at Dhuhr time with one Adhan and two Iqamas.',
        'Devote the entire afternoon to heartfelt Dua, Dhikr, facing Qiblah with raised hands until sunset.',
        'The Prophet ﷺ said: "Hajj is Arafah" (Tirmidhi 889). Do not leave Arafah before total sunset.',
      ],
      duaAr: 'لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      duaReferenceAr: 'خير الدعاء دعاء يوم عرفة - سنن الترمذي (٣٥٨٥)',
      hadithReference: 'Sunan at-Tirmidhi 3585',
    ),
    HajjUmrahStep(
      id: 'hajj_3_muzdalifah',
      titleAr: '٣. ليلة العاشر - الإفاضة إلى مزدلفة',
      titleEn: '3. Night of the 10th - Muzdalifah',
      summaryAr: 'المسير بعد الغروب بسكينة وأداء صلاتي المغرب والعشاء جمع تأخير والمبيت حتى الفجر.',
      summaryEn: 'Departing Arafah after sunset with serenity, praying Maghrib & Isha combined at Muzdalifah, and resting until Fajr.',
      detailsAr: [
        'الدفع من عرفة إلى مزدلفة بعد مغيب الشمس بسكينة وهدوء مع التلبية.',
        'صلاة المغرب ثلاث ركعات والعشاء ركعتين جمع تأخير بأذان وإقامتين عند الوصول لمزدلفة.',
        'المبيت بمزدلفة حتى صلاة الفجر، ثم الوقوف عند المشعر الحرام وذكر الله حتى يسفر الصبح جداً.',
        'التقاط ٧ حصيات لرمي جمرة العقبة في يوم النحر (ويجوز أخذها من منى).',
        'يجوز للضعفة والنساء مغادرة مزدلفة بعد منتصف الليل.',
      ],
      detailsEn: [
        'Depart Arafah after sunset calmly chanting Talbiyah.',
        'Upon arriving in Muzdalifah, pray Maghrib (3) and Isha (2) combined with one Adhan and two Iqamas.',
        'Sleep until Fajr, pray Fajr at dawn, and stand at Mash\'ar al-Haram supplicating until bright dawn.',
        'Collect 7 small pebbles for Jamrat al-Aqaba (pebbles can also be taken from Mina).',
        'Weak individuals and women may depart Muzdalifah after midnight.',
      ],
      duaAr: 'فَإِذَا أَفَضْتُم مِّنْ عَرَفَاتٍ فَاذْكُرُوا اللَّهَ عِندَ الْمَشْعَرِ الْحَرَامِ',
      duaReferenceAr: 'سورة البقرة (١٩٨)',
      hadithReference: 'Quran 2:198, Sahih al-Bukhari 1682',
    ),
    HajjUmrahStep(
      id: 'hajj_4_nahr',
      titleAr: '٤. يوم النحر (١٠ ذو الحجة) - أعمال يوم العيد',
      titleEn: '4. Day of Nahr (10 Dhul-Hijjah) - Eid Day Rituals',
      summaryAr: 'رمي جمرة العقبة الكبرى بسبع حصيات، ونحر الهدي، والحلق أو التقصير، وطواف الإفاضة والسعي.',
      summaryEn: 'Stoning Jamrat al-Aqaba with 7 pebbles, slaughtering sacrifice, shaving/trimming, and Tawaf al-Ifadah.',
      detailsAr: [
        'التوجه من مزدلفة إلى منى قبل طلوع الشمس.',
        'رمي جمرة العقبة الكبرى بسبع حصيات متعاقبات مع التكبير مع كل حصاة: "الله أكبر"، وعندها ينقطع التلبية.',
        'ذبح الهدي للمتمتع والقارن.',
        'الحلق أو التقصير (والحلق أفضل للرجال)، وبه يحصل التحلل الأول (الأصغر) فيباح كل شيء إلا النساء.',
        'التوجه لمكة لأداء طواف الإفاضة (ركن الحج) وصلاة ركعتين، والسعي بين الصفا والمروة للمتمتع (وللقارن والمفرد إن لم يسعيا مع طواف القدوم)، وبه يتم التحلل الثاني (الأكبر).',
      ],
      detailsEn: [
        'Head to Mina from Muzdalifah before sunrise.',
        'Stone Jamrat al-Aqaba with 7 pebbles, saying "Allahu Akbar" with each throw. Stop chanting Talbiyah.',
        'Slaughter sacrificial animal (Hadi) for Tamattu\' and Qiran pilgrims.',
        'Shave or trim hair (Tahallul al-Asghar: all restrictions lifted except marital relations).',
        'Go to Makkah for Tawaf al-Ifadah and Sa\'i (Tahallul al-Akbar: all restrictions lifted).',
      ],
      duaAr: 'بِسْمِ اللَّهِ، وَاللَّهُ أَكْبَرُ، رَغْماً لِلشَّيْطَانِ وَرِضاً لِلرَّحْمَنِ',
      duaReferenceAr: 'أذكار الرمي - سنن البيهقي الكبرى (٩٥٨٥)',
      hadithReference: 'Sahih al-Bukhari 1720, Sahih Muslim 1218',
    ),
    HajjUmrahStep(
      id: 'hajj_5_tashriq',
      titleAr: '٥. أيام التشريق (١١، ١٢، ١٣ ذو الحجة)',
      titleEn: '5. Days of Tashriq (11, 12, 13 Dhul-Hijjah)',
      summaryAr: 'المبيت بمنى ورمي الجمرات الثلاث (الصغرى فالوسطى فالكبرى) كل يوم بعد زوال الشمس.',
      summaryEn: 'Overnight in Mina and stoning the 3 Jamarat each afternoon after Zawal.',
      detailsAr: [
        'المبيت بمنى ليالي أيام التشريق واجب عند جمهور أهل العلم.',
        'رمي الجمرات الثلاث كل يوم بعد زوال الشمس (دخول وقت الظهر): الجمرة الصغرى ثم الوسطى ثم الكبرى العقبة بسبع حصيات لكل منها (٢١ حصاة يومياً).',
        'يسن بعد رمي الجمرة الصغرى والوسطى التقدم جانباً واستقبال القبلة والدعاء طويلاً.',
        'يجوز للمتعجل الخروج من منى في اليوم الثاني عشر قبل مغيب الشمس، فإن غربت عليه الشمس بمنى لزمه المبيت ورمي اليوم الثالث عشر.',
      ],
      detailsEn: [
        'Staying overnight in Mina during Tashriq nights is obligatory according to the majority.',
        'Stone the three Jamarat sequentially after Zawal: Minor, Middle, then Major (Aqaba) with 7 pebbles each (21 pebbles daily).',
        'After the Minor and Middle Jamarat, step aside, face Qiblah, and make extended supplications.',
        'Pilgrims may depart Mina on the 12th before sunset (Ta\'ajjul); if sunset occurs while still in Mina, staying the 13th is required.',
      ],
      duaAr: 'وَاذْكُرُوا اللَّهَ فِي أَيَّامٍ مَّعْدُودَاتٍ',
      duaReferenceAr: 'سورة البقرة (٢٠٣) - أيام التشريق أيام أكل وشرب وذكر لله تعالى',
      hadithReference: 'Quran 2:203, Sahih Muslim 1141',
    ),
    HajjUmrahStep(
      id: 'hajj_6_wada',
      titleAr: '٦. طواف الوداع قبل مغادرة مكة',
      titleEn: '6. Farewell Tawaf (Tawaf al-Wada\')',
      summaryAr: 'الطواف حول الكعبة سبعة أشواط عند العزم على السفر خارج مكة، ويسقط عن الحائض والنفساء.',
      summaryEn: 'Circumambulating the Kaaba 7 times immediately prior to departing Makkah (exempt for menstruating women).',
      detailsAr: [
        'طواف الوداع واجب على غير أهل مكة عند العزم على الرحيل لقوله ﷺ: «لا ينفرن أحد حتى يكون آخر عهده بالبيت».',
        'سبعة أشواط حول الكعبة بلا رمل ولا اضطباع، ثم يصلي ركعتين ويغادر مباشرة.',
        'خفف الشارع عن المرأة الحائض والنفساء فلم يوجب عليهما طواف الوداع.',
      ],
      detailsEn: [
        'Farewell Tawaf is obligatory for non-residents before leaving Makkah.',
        '7 circuits without running or uncovered shoulder, followed by two Rakaat.',
        'Menstruating and postpartum women are exempted by the Sunnah.',
      ],
      duaAr: 'اللَّهُمَّ هَذَا بَيْتُكَ، وَأَنَا عَبْدُكَ وَابْنُ عَبْدِكَ، حَمَلْتَنِي عَلَى مَا سَخَّرْتَ لِي مِنْ خَلْقِكَ، حَتَّى سَيَّرْتَنِي فِي بِلادِكَ، وَبَلَّغْتَنِي بِنِعْمَتِكَ حَتَّى أَعَنْتَنِي عَلَى قَضَاءِ مَنَاسِكِي',
      duaReferenceAr: 'مأثور عن ابن عباس رضي الله عنهما - مصنف عبد الرزاق',
      hadithReference: 'Sahih al-Bukhari 1755, Sahih Muslim 1328',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadProgress();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('hajj_umrah_completed_steps') ?? [];
    if (mounted) {
      setState(() {
        _completedStepIds.addAll(saved);
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleStep(String stepId) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_completedStepIds.contains(stepId)) {
        _completedStepIds.remove(stepId);
      } else {
        _completedStepIds.add(stepId);
      }
    });
    await prefs.setStringList('hajj_umrah_completed_steps', _completedStepIds.toList());
  }

  Future<void> _resetProgress(BuildContext context, bool isArabic) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isArabic ? 'إعادة ضبط المتابعة' : 'Reset Checklist'),
        content: Text(
          isArabic
              ? 'هل ترغب في إعادة ضبط قائمة خطوات الحج والعمرة والبدء من جديد؟'
              : 'Do you want to reset your Hajj and Umrah checklist progress?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(isArabic ? 'إعادة ضبط' : 'Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _completedStepIds.clear();
      });
      await prefs.remove('hajj_umrah_completed_steps');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'دليل الحج والعمرة التفاعلي' : 'Hajj & Umrah Guide'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: isArabic ? 'إعادة ضبط' : 'Reset checklist',
            onPressed: () => _resetProgress(context, isArabic),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: isDark ? AppColors.gold : AppColors.tealPrimary,
          labelColor: isDark ? AppColors.gold : AppColors.tealPrimary,
          unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          tabs: [
            Tab(
              icon: const Icon(Icons.mosque_outlined, size: 20),
              text: isArabic ? 'صفة العمرة' : 'Umrah Guide',
            ),
            Tab(
              icon: const Icon(Icons.explore_outlined, size: 20),
              text: isArabic ? 'صفة الحج' : 'Hajj Guide',
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildStepsList(_umrahSteps, isArabic, isDark, isUmrah: true),
                _buildStepsList(_hajjSteps, isArabic, isDark, isUmrah: false),
              ],
            ),
    );
  }

  Widget _buildStepsList(
    List<HajjUmrahStep> steps,
    bool isArabic,
    bool isDark, {
    required bool isUmrah,
  }) {
    final completedCount = steps.where((s) => _completedStepIds.contains(s.id)).length;
    final totalCount = steps.length;
    final progressFraction = totalCount > 0 ? completedCount / totalCount : 0.0;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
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
                ? 'تنبيه فقهي وإرشادي: هذا الدليل تلخيص تعليمي استرشادي لأنساك العمرة والحج (على صفة التمتع) وفق هدي السنة النبوية، مع وجود تنوع وفروق فقهية معتبرة بين المذاهب الإسلامية. '
                : 'Educational & Fiqh Notice: This guide is an instructional summary of Umrah and Hajj (Tamattu\') based on prophetic Sunnah. Legitimate juristic variations exist across legal schools. ',
            style: TextStyle(
              fontSize: 11,
              height: 1.4,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
        ),
        // Progress header card
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isArabic
                        ? 'متابعة خطوات ${isUmrah ? "العمرة" : "الحج"}'
                        : '${isUmrah ? "Umrah" : "Hajj"} Progress',
                    style: AppTypography.headlineMedium(context),
                  ),
                  Text(
                    '$completedCount / $totalCount',
                    style: AppTypography.titleMedium(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progressFraction,
                  minHeight: 8,
                  backgroundColor: isDark ? AppColors.darkSurfaceSubtle : Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    completedCount == totalCount ? Colors.green : (isDark ? AppColors.gold : AppColors.tealPrimary),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                completedCount == totalCount
                    ? (isArabic ? 'تقبل الله نسككم وطاعتكم!' : 'May Allah accept your pilgrimage!')
                    : (isArabic
                        ? 'انقر على المربع عند إتمام كل خطوة لحفظ تقدمك دون اتصال.'
                        : 'Tap the checkbox as you complete each ritual to track progress offline.'),
                style: AppTypography.bodySmall(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Steps cards
        ...steps.map((step) => _buildStepCard(step, isArabic, isDark)),
      ],
    );
  }

  Widget _buildStepCard(HajjUmrahStep step, bool isArabic, bool isDark) {
    final isDone = _completedStepIds.contains(step.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            leading: IconButton(
              icon: Icon(
                isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isDone
                    ? Colors.green
                    : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                size: 26,
              ),
              onPressed: () => _toggleStep(step.id),
            ),
            title: Text(
              isArabic ? step.titleAr : step.titleEn,
              style: AppTypography.bodyMedium(context).copyWith(
                fontWeight: FontWeight.bold,
                decoration: isDone ? TextDecoration.lineThrough : null,
                color: isDone
                    ? (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)
                    : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                isArabic ? step.summaryAr : step.summaryEn,
                style: AppTypography.bodySmall(context),
              ),
            ),
            children: [
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.sm),

              // Step detailed instructions
              ...List.generate(
                isArabic ? step.detailsAr.length : step.detailsEn.length,
                (idx) {
                  final bullet = isArabic ? step.detailsAr[idx] : step.detailsEn[idx];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 6, right: 6),
                          child: CircleAvatar(
                            radius: 3,
                            backgroundColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            bullet,
                            style: AppTypography.bodyMedium(context).copyWith(height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Optional Dua block
              if (step.duaAr != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceSubtle
                        : AppColors.tealPrimary.withAlpha(15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark
                          ? AppColors.gold.withAlpha(60)
                          : AppColors.tealPrimary.withAlpha(40),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isArabic ? 'الدعاء المأثور:' : 'Prescribed Supplication:',
                            style: AppTypography.titleMedium(context).copyWith(
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy, size: 18),
                            visualDensity: VisualDensity.compact,
                            tooltip: isArabic ? 'نسخ الدعاء' : 'Copy supplication',
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: step.duaAr!));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(isArabic ? 'تم نسخ الدعاء' : 'Dua copied to clipboard'),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        step.duaAr!,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: AppTypography.quranVerse(context).copyWith(fontSize: 20),
                      ),
                      if (step.duaReferenceAr != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          isArabic ? step.duaReferenceAr! : (step.hadithReference ?? step.duaReferenceAr!),
                          textAlign: isArabic ? TextAlign.left : TextAlign.right,
                          style: AppTypography.bodySmall(context).copyWith(
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}
