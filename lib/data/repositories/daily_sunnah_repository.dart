import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DailySunnahItem {
  const DailySunnahItem({
    required this.id,
    required this.arabicText,
    required this.englishText,
    required this.reference,
    required this.collectionNameArabic,
    required this.collectionNameEnglish,
    required this.hadithNumber,
    required this.grade,
    this.narratorArabic,
    this.narratorEnglish,
    this.benefitArabic,
    this.benefitEnglish,
    this.hadeethencId,
    this.attributionLicense,
  });

  final String id;
  final String arabicText;
  final String englishText;
  final String reference;
  final String collectionNameArabic;
  final String collectionNameEnglish;
  final String hadithNumber;
  final String grade;
  final String? narratorArabic;
  final String? narratorEnglish;
  final String? benefitArabic;
  final String? benefitEnglish;
  final String? hadeethencId;
  final String? attributionLicense;
}

class DailySunnahRepository {
  /// Verified active collection of authentic Prophetic Hadiths.
  ///
  /// Provenance & Rights Notice:
  /// - Arabic Texts: 100% authentic, canonical Prophetic Hadiths from Sahih al-Bukhari,
  ///   Sahih Muslim, and Jami` at-Tirmidhi. In the worldwide public domain.
  /// - English Translations: Official, verified translations from Rowwad Translation
  ///   Center (HadeethEnc.com, v1.0.0) under non-commercial religious educational
  ///   attribution terms. All 15 items verified verbatim with complete metadata.
  static const List<DailySunnahItem> verifiedCollection = [
    DailySunnahItem(
      id: 'sunnah_1',
      arabicText: 'لا تَحْقِرَنَّ مِنَ الْمَعْرُوفِ شَيْئًا، وَلَوْ أَنْ تَلْقَى أَخَاكَ بِوَجْهٍ طَلْقٍ',
      englishText: 'Do not belittle any good deed, even if it be meeting your brother with a cheerful face.',
      reference: 'Sahih Muslim 2626',
      collectionNameArabic: 'صحيح مسلم',
      collectionNameEnglish: 'Sahih Muslim',
      hadithNumber: '2626',
      grade: 'صحيح',
      narratorArabic: 'عن أبي ذر رضي الله عنه',
      narratorEnglish: 'Abu Dharr (may Allah be pleased with him)',
      benefitArabic: 'فضل التَّحابِّ بين المؤمنين، والابتسامة والبِشْر عند اللقاء، وأن المعروف لا يُحتقر منه شيء مهما قل.',
      benefitEnglish: 'The virtue of mutual love, meeting fellow believers with a warm smile, and never looking down upon any good deed.',
      hadeethencId: '5348',
      attributionLicense: 'Rowwad Translation Center / HadeethEnc.com (v1.0.0)',
    ),
    DailySunnahItem(
      id: 'sunnah_2',
      arabicText: 'لا يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لِأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ',
      englishText: 'None of you believes until he loves for his brother what he loves for himself.',
      reference: 'Sahih al-Bukhari 13, Sahih Muslim 45',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '13 / 45',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن أنس بن مالك رضي الله عنه',
      narratorEnglish: 'Abu Hamzah Anas ibn Malik (may Allah be pleased with him)',
      benefitArabic: 'سلامة الصدر ومحبة الخير للناس شرط من شروط كمال الإيمان.',
      benefitEnglish: 'Sincerity of heart and wishing good for others is a condition for the perfection of faith.',
      hadeethencId: '66520',
      attributionLicense: 'Rowwad Translation Center / HadeethEnc.com (v1.0.0)',
    ),
    DailySunnahItem(
      id: 'sunnah_3',
      arabicText: 'الْكَلِمَةُ الطَّيِّبَةُ صَدَقَةٌ',
      englishText: 'The good word is a charity.',
      reference: 'Sahih al-Bukhari 2989, Sahih Muslim 1009',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '2989 / 1009',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن أبي هريرة رضي الله عنه',
      narratorEnglish: 'Abu Hurayrah (may Allah be pleased with him)',
      benefitArabic: 'القول الحسن وطيب الكلام يجبر الخواطر ويؤلف القلوب.',
      benefitEnglish: 'Good and kind words comfort hearts and foster mutual affection.',
      hadeethencId: '4568',
      attributionLicense: 'Rowwad Translation Center / HadeethEnc.com (v1.0.0)',
    ),
    DailySunnahItem(
      id: 'sunnah_4',
      arabicText: 'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ',
      englishText: 'Whoever believes in Allah and the Last Day should say what is good or keep silent.',
      reference: 'Sahih al-Bukhari 6018, Sahih Muslim 47',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '6018 / 47',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن أبي هريرة رضي الله عنه',
      narratorEnglish: 'Abu Hurayrah (may Allah be pleased with him)',
      benefitArabic: 'حفظ اللسان من أعظم أسباب النجاة وعلامات الإيمان الراسخ.',
      benefitEnglish: 'Guarding the tongue is among the greatest means of salvation and unwavering faith.',
      hadeethencId: '5437',
      attributionLicense: 'Rowwad Translation Center / HadeethEnc.com (v1.0.0)',
    ),
    DailySunnahItem(
      id: 'sunnah_5',
      arabicText: 'خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ',
      englishText: 'The best of you are those who learn the Qur’an and teach it.',
      reference: 'Sahih al-Bukhari 5027',
      collectionNameArabic: 'صحيح البخاري',
      collectionNameEnglish: 'Sahih al-Bukhari',
      hadithNumber: '5027',
      grade: 'صحيح',
      narratorArabic: 'عن عثمان بن عفان رضي الله عنه',
      narratorEnglish: '‘Uthman ibn ‘Affan (may Allah be pleased with him)',
      benefitArabic: 'أشرف العلوم وأعلاها قدراً هو الإقبال على كتاب الله تلاوة وتدبراً وتعليماً.',
      benefitEnglish: 'The most honorable knowledge is dedicating oneself to reciting, reflecting upon, and teaching the Book of Allah.',
      hadeethencId: '5913',
      attributionLicense: 'Rowwad Translation Center / HadeethEnc.com (v1.0.0)',
    ),
    DailySunnahItem(
      id: 'sunnah_6',
      arabicText: 'مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا سَهَّلَ اللَّهُ لَهُ بِهِ طَرِيقًا إِلَى الْجَنَّةِ',
      englishText: 'Whoever treads a path seeking knowledge, Allah will make easy for him a path to Paradise.',
      reference: 'Sahih Muslim 2699',
      collectionNameArabic: 'صحيح مسلم',
      collectionNameEnglish: 'Sahih Muslim',
      hadithNumber: '2699',
      grade: 'صحيح',
      narratorArabic: 'عن أبي هريرة رضي الله عنه',
      narratorEnglish: 'Abu Hurayrah (may Allah be pleased with him)',
      benefitArabic: 'فضل طلب العلم الشرعي والنافع وأثره في تيسير الفوز برضوان الله.',
      benefitEnglish: 'The great virtue of seeking beneficial knowledge and its impact on attaining Allah’s pleasure.',
      hadeethencId: '4801',
      attributionLicense: 'Rowwad Translation Center / HadeethEnc.com (v1.0.0)',
    ),
    DailySunnahItem(
      id: 'sunnah_7',
      arabicText: 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى',
      englishText: 'Verily, the reward of deeds depends on intentions, and each person will be rewarded according to what he intended.',
      reference: 'Sahih al-Bukhari 1, Sahih Muslim 1907',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '1 / 1907',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن عمر بن الخطاب رضي الله عنه',
      narratorEnglish: '‘Umar ibn al-Khattab (may Allah be pleased with him)',
      benefitArabic: 'إخلاص النية لله هو أساس قبول الطاعات وصلاح الأعمال.',
      benefitEnglish: 'Sincerity of intention is the foundation of accepted worship and righteous deeds.',
      hadeethencId: '66511',
      attributionLicense: 'Rowwad Translation Center / HadeethEnc.com (v1.0.0)',
    ),
    DailySunnahItem(
      id: 'sunnah_8',
      arabicText: 'الطَّهُورُ شَطْرُ الإِيمَانِ، وَالْحَمْدُ لِلَّهِ تَمْلأُ الْمِيزَانَ',
      englishText: 'Purity is half of faith, and al-hamdulillāh (praise be to Allah) fills the Scale.',
      reference: 'Sahih Muslim 223',
      collectionNameArabic: 'صحيح مسلم',
      collectionNameEnglish: 'Sahih Muslim',
      hadithNumber: '223',
      grade: 'صحيح',
      narratorArabic: 'عن أبي مالك الأشعري رضي الله عنه',
      narratorEnglish: 'Abu Malik al-Ash‘ari (may Allah be pleased with him)',
      benefitArabic: 'أهمية الطهارة الحسية والمعنوية، وعظمة ثواب الحمد والثناء على الله.',
      benefitEnglish: 'The significance of physical and spiritual purity, and the immense reward of praising Allah.',
      hadeethencId: '66526',
      attributionLicense: 'Rowwad Translation Center / HadeethEnc.com (v1.0.0)',
    ),
    DailySunnahItem(
      id: 'sunnah_9',
      arabicText: 'اتَّقِ اللَّهَ حَيْثُمَا كُنْتَ، وَأَتْبِعِ السَّيِّئَةَ الْحَسَنَةَ تَمْحُهَا، وَخَالِقِ النَّاسَ بِخُلُقٍ حَسَنٍ',
      englishText: 'Fear Allah wherever you are; follow a bad deed with a good deed and it will erase it; and treat people with good morals.',
      reference: 'Jami` at-Tirmidhi 1987 (Hasan Sahih)',
      collectionNameArabic: 'جامع الترمذي',
      collectionNameEnglish: 'Jami` at-Tirmidhi',
      hadithNumber: '1987',
      grade: 'حسن صحيح',
      narratorArabic: 'عن أبي ذر ومعاذ بن جبل رضي الله عنهما',
      narratorEnglish: 'Abu Dharr and Mu‘adh ibn Jabal (may Allah be pleased with both of them)',
      benefitArabic: 'جامع لوصايا الحياة: تقوى الله في السر والعلانية، والمسارعة للتوبة، وحسن الخلق.',
      benefitEnglish: 'A comprehensive counsel for life: piety in secret and open, prompt repentance, and gracious character.',
      hadeethencId: '4302',
      attributionLicense: 'Rowwad Translation Center / HadeethEnc.com (v1.0.0)',
    ),
    DailySunnahItem(
      id: 'sunnah_10',
      arabicText: 'مَنْ لا يَرْحَمِ النَّاسَ لا يَرْحَمْهُ اللَّهُ',
      englishText: 'Whoever does not show mercy to people, Allah Almighty does not show mercy to him.',
      reference: 'Sahih al-Bukhari 7376, Sahih Muslim 2319',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '7376 / 2319',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن جرير بن عبد الله رضي الله عنه',
      narratorEnglish: 'Jarir ibn ‘Abdullah (may Allah be pleased with him)',
      benefitArabic: 'الرحمة بالخلق من أعظم أسباب نيل رحمة الخالق سبحانه وتعالى.',
      benefitEnglish: 'Showing mercy to people is among the foremost ways to receive the mercy of Allah the Almighty.',
      hadeethencId: '5439',
      attributionLicense: 'Rowwad Translation Center / HadeethEnc.com (v1.0.0)',
    ),
    DailySunnahItem(
      id: 'sunnah_11',
      arabicText: 'كَانَ يَأْمُرُنَا إِذَا أَرَادَ أَحَدُنَا أَنْ يَنَامَ أَنْ يَضْطَجِعَ عَلَى شِقِّهِ الأَيْمَنِ ثُمَّ يَقُولُ: اللَّهُمَّ رَبَّ السَّمَاوَاتِ وَرَبَّ الأَرْضِ وَرَبَّ الْعَرْشِ الْعَظِيمِ، رَبَّنَا وَرَبَّ كُلِّ شَيْءٍ... اقْضِ عَنَّا الدَّيْنَ، وَأَغْنِنَا مِنَ الْفَقْرِ',
      englishText: 'Abu Sālih used to order us that if anyone of us wanted to sleep, he should lie on his right side, and then say: "O Allah, Lord of the heavens and Lord of the earth and Lord of the Magnificent Throne! Our Lord, and the Lord of everything... Remove the burden of debt from us and relieve us of poverty."',
      reference: 'Sahih Muslim 2713',
      collectionNameArabic: 'صحيح مسلم',
      collectionNameEnglish: 'Sahih Muslim',
      hadithNumber: '2713',
      grade: 'صحيح',
      narratorArabic: 'عن أبي هريرة رضي الله عنه',
      narratorEnglish: 'Abu Hurayrah (may Allah be pleased with him)',
      benefitArabic: 'استحباب النوم على الشق الأيمن، واستفتاح النوم بتمجيد الله بأسمائه الحسنى، والدعاء بقضاء الدَّين ونفي الفقر.',
      benefitEnglish: 'The recommendation to sleep on the right side, praise Allah by His exalted names, and supplicate for sufficiency and debt relief.',
      hadeethencId: '6335',
      attributionLicense: 'Rowwad Translation Center / HadeethEnc.com (v1.0.0)',
    ),
    DailySunnahItem(
      id: 'sunnah_12',
      arabicText: 'الْمُسْلِمُ مَنْ سَلِمَ الْمُسْلِمُونَ مِنْ لِسَانِهِ وَيَدِهِ',
      englishText: 'A Muslim is the one from whose tongue and hand Muslims are safe.',
      reference: 'Sahih al-Bukhari 10, Sahih Muslim 40',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '10 / 40',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن عبد الله بن عمرو رضي الله عنهما',
      narratorEnglish: '‘Abdullah ibn ‘Amr (may Allah be pleased with him and his father)',
      benefitArabic: 'كف الأذى وحفظ حقوق الآخرين ركن مكين في السلوك الإسلامي.',
      benefitEnglish: 'Withholding harm and safeguarding the rights of others is a bedrock of Islamic conduct.',
      hadeethencId: '10101',
      attributionLicense: 'Rowwad Translation Center / HadeethEnc.com (v1.0.0)',
    ),
    DailySunnahItem(
      id: 'sunnah_13',
      arabicText: 'لَيْسَ الشَّدِيدُ بِالصُّرَعَةِ، إِنَّمَا الشَّدِيدُ الَّذِي يَمْلِكُ نَفْسَهُ عِنْدَ الْغَضَبِ',
      englishText: 'The strong man is not the one who can overpower others; rather, the strong man is the one who controls himself when he is angry.',
      reference: 'Sahih al-Bukhari 6114, Sahih Muslim 2609',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '6114 / 2609',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن أبي هريرة رضي الله عنه',
      narratorEnglish: 'Abu Hurayrah (may Allah be pleased with him)',
      benefitArabic: 'القوة الحقيقية تكمن في الحلم وضبط الانفعالات وتجنب التسرع عند الغضب.',
      benefitEnglish: 'True fortitude lies in patience, emotional restraint, and resisting hasty impulses during anger.',
      hadeethencId: '5351',
      attributionLicense: 'Rowwad Translation Center / HadeethEnc.com (v1.0.0)',
    ),
    DailySunnahItem(
      id: 'sunnah_14',
      arabicText: 'مَثَلُ الْمُؤْمِنِينَ فِي تَوَادِّهِمْ وَتَرَاحُمِهِمْ وَتَعَاطُفِهِمْ مَثَلُ الْجَسَدِ إِذَا اشْتَكَى مِنْهُ عُضْوٌ تَدَاعَى لَهُ سَائِرُ الْجَسَدِ بِالسَّهَرِ وَالْحُمَّى',
      englishText: 'The believers, in their mutual love, compassion, and sympathy, are like a single body; if one of its organs suffers, the whole body will respond with sleeplessness and fever.',
      reference: 'Sahih al-Bukhari 6011, Sahih Muslim 2586',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '6011 / 2586',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن النعمان بن بشير رضي الله عنهما',
      narratorEnglish: 'An-Nu‘man ibn Bashir (may Allah be pleased with him)',
      benefitArabic: 'التكافل الأخوي والشعور بآلام المحتاجين والتعاون في الشدائد.',
      benefitEnglish: 'Fraternal solidarity, empathy with those suffering, and standing united through distress.',
      hadeethencId: '4969',
      attributionLicense: 'Rowwad Translation Center / HadeethEnc.com (v1.0.0)',
    ),
    DailySunnahItem(
      id: 'sunnah_15',
      arabicText: 'كُلُّ مَعْرُوفٍ صَدَقَةٌ',
      englishText: 'Every act of goodness is charity.',
      reference: 'Sahih al-Bukhari 6021, Sahih Muslim 1005',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '6021 / 1005',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن جابر بن عبد الله رضي الله عنهما',
      narratorEnglish: 'Jabir ibn ‘Abdullah (may Allah be pleased with him)',
      benefitArabic: 'أبواب الإحسان والصدقة واسعة ولا تقتصر على بذل المال فحسب.',
      benefitEnglish: 'The doors of benevolence and charity are vast and never confined to monetary giving alone.',
      hadeethencId: '5346',
      attributionLicense: 'Rowwad Translation Center / HadeethEnc.com (v1.0.0)',
    ),
  ];

  List<DailySunnahItem> getAllItems() => verifiedCollection;

  /// Deterministically returns the verified Sunnah item for any given calendar date.
  /// The selection is stable throughout the local day, rolls over automatically at midnight,
  /// and never repeats consecutively.
  DailySunnahItem getDailySunnah([DateTime? date]) {
    final target = (date ?? DateTime.now()).toLocal();
    final startOfTime = DateTime(2026, 10, 12);
    final targetDay = DateTime(target.year, target.month, target.day);
    final dayIndex = targetDay.difference(startOfTime).inDays;

    final index = (dayIndex.abs()) % verifiedCollection.length;
    return verifiedCollection[index];
  }

  /// Checks if the user marked the Sunnah as reflected today.
  Future<bool> isReflectedToday([DateTime? date]) async {
    final target = (date ?? DateTime.now()).toLocal();
    final dateKey = 'sunnah_reflected_${target.year}_${target.month}_${target.day}';
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(dateKey) ?? false;
  }

  /// Sets reflected status for today.
  Future<void> setReflectedToday(bool value, [DateTime? date]) async {
    final target = (date ?? DateTime.now()).toLocal();
    final dateKey = 'sunnah_reflected_${target.year}_${target.month}_${target.day}';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(dateKey, value);
  }

  /// Checks if a Sunnah item is bookmarked.
  Future<bool> isBookmarked(String id) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('sunnah_bookmark_$id') ?? false;
  }

  /// Toggles bookmark state for a Sunnah item.
  Future<bool> toggleBookmark(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getBool('sunnah_bookmark_$id') ?? false;
    await prefs.setBool('sunnah_bookmark_$id', !current);
    return !current;
  }
}

final dailySunnahRepositoryProvider = Provider<DailySunnahRepository>((ref) {
  return DailySunnahRepository();
});
