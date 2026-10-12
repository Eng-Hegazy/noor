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
}

class DailySunnahRepository {
  static const List<DailySunnahItem> verifiedCollection = [
    DailySunnahItem(
      id: 'sunnah_1',
      arabicText: 'تَبَسُّمُكَ فِي وَجْهِ أَخِيكَ لَكَ صَدَقَةٌ',
      englishText: 'Smiling in the face of your brother is an act of charity.',
      reference: 'Jami` at-Tirmidhi 1956 (Sahih)',
      collectionNameArabic: 'جامع الترمذي',
      collectionNameEnglish: 'Jami` at-Tirmidhi',
      hadithNumber: '1956',
      grade: 'صحيح',
      narratorArabic: 'عن أبي ذر رضي الله عنه',
      narratorEnglish: 'Narrated by Abu Dharr (may Allah be pleased with him)',
      benefitArabic: 'طلاقة الوجه وإدخال السرور على المسلمين من شعب الإيمان والصدقات المعنوية.',
      benefitEnglish: 'A cheerful disposition and bringing joy to others are acts of voluntary charity.',
    ),
    DailySunnahItem(
      id: 'sunnah_2',
      arabicText: 'لا يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لِأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ',
      englishText: 'None of you truly believes until he loves for his brother what he loves for himself.',
      reference: 'Sahih al-Bukhari 13, Sahih Muslim 45',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '13 / 45',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن أنس بن مالك رضي الله عنه',
      narratorEnglish: 'Narrated by Anas ibn Malik (may Allah be pleased with him)',
      benefitArabic: 'سلامة الصدر ومحبة الخير للناس شرط من شروط كمال الإيمان.',
      benefitEnglish: 'Wishing goodness for others is an essential requirement of complete faith.',
    ),
    DailySunnahItem(
      id: 'sunnah_3',
      arabicText: 'الْكَلِمَةُ الطَّيِّبَةُ صَدَقَةٌ',
      englishText: 'A good word is a charitable deed.',
      reference: 'Sahih al-Bukhari 2989, Sahih Muslim 1009',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '2989 / 1009',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن أبي هريرة رضي الله عنه',
      narratorEnglish: 'Narrated by Abu Hurairah (may Allah be pleased with him)',
      benefitArabic: 'القول الحسن وطيب الكلام يجبر الخواطر ويؤلف القلوب.',
      benefitEnglish: 'Kind speech mends hearts and creates harmony between people.',
    ),
    DailySunnahItem(
      id: 'sunnah_4',
      arabicText: 'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ',
      englishText: 'Whoever believes in Allah and the Last Day should speak good or remain silent.',
      reference: 'Sahih al-Bukhari 6018, Sahih Muslim 47',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '6018 / 47',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن أبي هريرة رضي الله عنه',
      narratorEnglish: 'Narrated by Abu Hurairah (may Allah be pleased with him)',
      benefitArabic: 'حفظ اللسان من أعظم أسباب النجاة وعلامات الإيمان الراسخ.',
      benefitEnglish: 'Guarding the tongue from harm is a cornerstone of faith.',
    ),
    DailySunnahItem(
      id: 'sunnah_5',
      arabicText: 'خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ',
      englishText: 'The best among you are those who learn the Quran and teach it.',
      reference: 'Sahih al-Bukhari 5027',
      collectionNameArabic: 'صحيح البخاري',
      collectionNameEnglish: 'Sahih al-Bukhari',
      hadithNumber: '5027',
      grade: 'صحيح',
      narratorArabic: 'عن عثمان بن عفان رضي الله عنه',
      narratorEnglish: 'Narrated by Uthman ibn Affan (may Allah be pleased with him)',
      benefitArabic: 'أشرف العلوم وأعلاها قدراً هو الإقبال على كتاب الله تلاوة وتدبراً وتعليماً.',
      benefitEnglish: 'The noblest endeavor is studying the Quran and conveying its teachings.',
    ),
    DailySunnahItem(
      id: 'sunnah_6',
      arabicText: 'مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا سَهَّلَ اللَّهُ لَهُ بِهِ طَرِيقًا إِلَى الْجَنَّةِ',
      englishText: 'Whoever treads a path seeking knowledge, Allah will make easy for him the path to Paradise.',
      reference: 'Sahih Muslim 2699',
      collectionNameArabic: 'صحيح مسلم',
      collectionNameEnglish: 'Sahih Muslim',
      hadithNumber: '2699',
      grade: 'صحيح',
      narratorArabic: 'عن أبي هريرة رضي الله عنه',
      narratorEnglish: 'Narrated by Abu Hurairah (may Allah be pleased with him)',
      benefitArabic: 'فضل طلب العلم الشرعي والنافع وأثره في تيسير الفوز برضوان الله.',
      benefitEnglish: 'Seeking beneficial knowledge paves the way toward eternal success in Jannah.',
    ),
    DailySunnahItem(
      id: 'sunnah_7',
      arabicText: 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى',
      englishText: 'Actions are judged by intentions, and every person will get what he intended.',
      reference: 'Sahih al-Bukhari 1, Sahih Muslim 1907',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '1 / 1907',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن عمر بن الخطاب رضي الله عنه',
      narratorEnglish: 'Narrated by Umar ibn al-Khattab (may Allah be pleased with him)',
      benefitArabic: 'إخلاص النية لله هو أساس قبول الطاعات وصلاح الأعمال.',
      benefitEnglish: 'Sincerity of purpose transforms ordinary daily routines into sacred worship.',
    ),
    DailySunnahItem(
      id: 'sunnah_8',
      arabicText: 'الطَّهُورُ شَطْرُ الإِيمَانِ، وَالْحَمْدُ لِلَّهِ تَمْلأُ الْمِيزَانَ',
      englishText: 'Purity is half of faith, and Alhamdulillah (praise be to Allah) fills the scale.',
      reference: 'Sahih Muslim 223',
      collectionNameArabic: 'صحيح مسلم',
      collectionNameEnglish: 'Sahih Muslim',
      hadithNumber: '223',
      grade: 'صحيح',
      narratorArabic: 'عن أبي مالك الأشعري رضي الله عنه',
      narratorEnglish: 'Narrated by Abu Malik al-Ashari (may Allah be pleased with him)',
      benefitArabic: 'أهمية الطهارة الحسية والمعنوية، وعظمة ثواب الحمد والثناء على الله.',
      benefitEnglish: 'Physical and spiritual cleanliness are vital components of true faith.',
    ),
    DailySunnahItem(
      id: 'sunnah_9',
      arabicText: 'اتَّقِ اللَّهَ حَيْثُمَا كُنْتَ، وَأَتْبِعِ السَّيِّئَةَ الْحَسَنَةَ تَمْحُهَا، وَخَالِقِ النَّاسَ بِخُلُقٍ حَسَنٍ',
      englishText: 'Be mindful of Allah wherever you are, follow up a bad deed with a good deed which will wipe it out, and treat people with good character.',
      reference: 'Jami` at-Tirmidhi 1987 (Hasan Sahih)',
      collectionNameArabic: 'جامع الترمذي',
      collectionNameEnglish: 'Jami` at-Tirmidhi',
      hadithNumber: '1987',
      grade: 'حسن صحيح',
      narratorArabic: 'عن أبي ذر ومعاذ بن جبل رضي الله عنهما',
      narratorEnglish: 'Narrated by Abu Dharr & Muadh ibn Jabal',
      benefitArabic: 'جامع لوصايا الحياة: تقوى الله في السر والعلانية، والمسارعة للتوبة، وحسن الخلق.',
      benefitEnglish: 'A comprehensive rule of life: constant mindfulness of God, prompt repentance, and excellent conduct.',
    ),
    DailySunnahItem(
      id: 'sunnah_10',
      arabicText: 'مَنْ لا يَرْحَمِ النَّاسَ لا يَرْحَمْهُ اللَّهُ',
      englishText: 'He who is not merciful to people will not receive mercy from Allah.',
      reference: 'Sahih al-Bukhari 7376, Sahih Muslim 2319',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '7376 / 2319',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن جرير بن عبد الله رضي الله عنه',
      narratorEnglish: 'Narrated by Jarir ibn Abdullah (may Allah be pleased with him)',
      benefitArabic: 'الرحمة بالخلق من أعظم أسباب نيل رحمة الخالق سبحانه وتعالى.',
      benefitEnglish: 'Showing compassion to fellow creation invites divine mercy.',
    ),
    DailySunnahItem(
      id: 'sunnah_11',
      arabicText: 'أَحَبُّ الأَعْمَالِ إِلَى اللَّهِ أَدْوَمُهَا وَإِنْ قَلَّ',
      englishText: 'The deeds most loved by Allah are those done regularly, even if they are few.',
      reference: 'Sahih al-Bukhari 6464, Sahih Muslim 783',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '6464 / 783',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن عائشة رضي الله عنها',
      narratorEnglish: 'Narrated by Aisha (may Allah be pleased with her)',
      benefitArabic: 'المداومة على الطاعة القليلة خير من انقطاع العمل بعد كثرته.',
      benefitEnglish: 'Consistency in small, sincere deeds is beloved to the Creator.',
    ),
    DailySunnahItem(
      id: 'sunnah_12',
      arabicText: 'الْمُسْلِمُ مَنْ سَلِمَ الْمُسْلِمُونَ مِنْ لِسَانِهِ وَيَدِهِ',
      englishText: 'A true Muslim is the one from whose tongue and hand others are safe.',
      reference: 'Sahih al-Bukhari 10, Sahih Muslim 40',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '10 / 40',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن عبد الله بن عمرو رضي الله عنهما',
      narratorEnglish: 'Narrated by Abdullah ibn Amr (may Allah be pleased with them)',
      benefitArabic: 'كف الأذى وحفظ حقوق الآخرين ركن مكين في السلوك الإسلامي.',
      benefitEnglish: 'Refraining from harming others physically or verbally defines genuine integrity.',
    ),
    DailySunnahItem(
      id: 'sunnah_13',
      arabicText: 'لَيْسَ الشَّدِيدُ بِالصُّرَعَةِ، إِنَّمَا الشَّدِيدُ الَّذِي يَمْلِكُ نَفْسَهُ عِنْدَ الْغَضَبِ',
      englishText: 'The strong is not the one who overcomes the people by his strength, but the one who controls himself while in anger.',
      reference: 'Sahih al-Bukhari 6114, Sahih Muslim 2609',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '6114 / 2609',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن أبي هريرة رضي الله عنه',
      narratorEnglish: 'Narrated by Abu Hurairah (may Allah be pleased with him)',
      benefitArabic: 'القوة الحقيقية تكمن في الحلم وضبط الانفعالات وتجنب التسرع عند الغضب.',
      benefitEnglish: 'True inner strength is mastery over anger and emotional resilience.',
    ),
    DailySunnahItem(
      id: 'sunnah_14',
      arabicText: 'مَثَلُ الْمُؤْمِنِينَ فِي تَوَادِّهِمْ وَتَرَاحُمِهِمْ وَتَعَاطُفِهِمْ مَثَلُ الْجَسَدِ إِذَا اشْتَكَى مِنْهُ عُضْوٌ تَدَاعَى لَهُ سَائِرُ الْجَسَدِ بِالسَّهَرِ وَالْحُمَّى',
      englishText: 'The believers in their mutual kindness, compassion and sympathy are like one body: when one limb suffers, the whole body responds with wakefulness and fever.',
      reference: 'Sahih al-Bukhari 6011, Sahih Muslim 2586',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '6011 / 2586',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن النعمان بن بشير رضي الله عنهما',
      narratorEnglish: 'Narrated by An-Numan ibn Bashir',
      benefitArabic: 'التكافل الأخوي والشعور بآلام المحتاجين والتعاون في الشدائد.',
      benefitEnglish: 'Empathy and mutual support bind the faithful as a unified caring community.',
    ),
    DailySunnahItem(
      id: 'sunnah_15',
      arabicText: 'كُلُّ مَعْرُوفٍ صَدَقَةٌ',
      englishText: 'Every act of goodness is an act of charity.',
      reference: 'Sahih al-Bukhari 6021, Sahih Muslim 1005',
      collectionNameArabic: 'صحيح البخاري ومسلم',
      collectionNameEnglish: 'Sahih al-Bukhari & Sahih Muslim',
      hadithNumber: '6021 / 1005',
      grade: 'صحيح متفق عليه',
      narratorArabic: 'عن جابر بن عبد الله رضي الله عنهما',
      narratorEnglish: 'Narrated by Jabir ibn Abdullah (may Allah be pleased with them)',
      benefitArabic: 'أبواب الإحسان والصدقة واسعة ولا تقتصر على بذل المال فحسب.',
      benefitEnglish: 'Charity extends far beyond monetary gifts to include every thoughtful, helpful act.',
    ),
  ];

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
