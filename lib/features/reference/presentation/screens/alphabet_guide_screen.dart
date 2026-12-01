import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/app_state_widget.dart';

class ArabicLetter {
  final String letter;
  final String nameAr;
  final String nameEn;
  final String isolated;
  final String initial;
  final String medial;
  final String finalForm;
  final String makhrajAr;
  final String makhrajEn;
  final String exampleWord;
  final String exampleAyah;
  final String exampleSurah;

  const ArabicLetter({
    required this.letter,
    required this.nameAr,
    required this.nameEn,
    required this.isolated,
    required this.initial,
    required this.medial,
    required this.finalForm,
    required this.makhrajAr,
    required this.makhrajEn,
    required this.exampleWord,
    required this.exampleAyah,
    required this.exampleSurah,
  });
}

class TajweedRuleItem {
  final String titleAr;
  final String titleEn;
  final String descriptionAr;
  final String descriptionEn;
  final String lettersAr;
  final List<String> examplesAr;

  const TajweedRuleItem({
    required this.titleAr,
    required this.titleEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.lettersAr,
    required this.examplesAr,
  });
}

class AlphabetGuideScreen extends StatefulWidget {
  const AlphabetGuideScreen({super.key});

  @override
  State<AlphabetGuideScreen> createState() => _AlphabetGuideScreenState();
}

class _AlphabetGuideScreenState extends State<AlphabetGuideScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  static const List<ArabicLetter> _letters = [
    ArabicLetter(
      letter: 'ا',
      nameAr: 'أَلِف',
      nameEn: 'Alif',
      isolated: 'ا',
      initial: 'ا',
      medial: 'ـا',
      finalForm: 'ـا',
      makhrajAr: 'الجوف (الخلاء الممتد في الحلق والفم)',
      makhrajEn: 'Al-Jawf (empty space in throat and mouth)',
      exampleWord: 'إِيمَان',
      exampleAyah: 'الَّذِينَ يُؤْمِنُونَ بِالْغَيْبِ',
      exampleSurah: 'البقرة: ٣',
    ),
    ArabicLetter(
      letter: 'ب',
      nameAr: 'بَاء',
      nameEn: 'Ba\'',
      isolated: 'ب',
      initial: 'بـ',
      medial: 'ـبـ',
      finalForm: 'ـب',
      makhrajAr: 'الشفتان مع انطباقهما',
      makhrajEn: 'Both lips pressed together firmly',
      exampleWord: 'بِسْمِ',
      exampleAyah: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      exampleSurah: 'الفاتحة: ١',
    ),
    ArabicLetter(
      letter: 'ت',
      nameAr: 'تَاء',
      nameEn: 'Ta\'',
      isolated: 'ت',
      initial: 'تـ',
      medial: 'ـتـ',
      finalForm: 'ـت',
      makhrajAr: 'طرف اللسان مع أصول الثنايا العليا',
      makhrajEn: 'Tip of the tongue with the roots of the upper front incisors',
      exampleWord: 'تَبَارَكَ',
      exampleAyah: 'تَبَارَكَ الَّذِي بِيَدِهِ الْمُلْكُ',
      exampleSurah: 'الملك: ١',
    ),
    ArabicLetter(
      letter: 'ث',
      nameAr: 'ثَاء',
      nameEn: 'Tha\'',
      isolated: 'ث',
      initial: 'ثـ',
      medial: 'ـثـ',
      finalForm: 'ـث',
      makhrajAr: 'طرف اللسان مع أطراف الثنايا العليا',
      makhrajEn: 'Tip of the tongue touching edges of the upper front teeth',
      exampleWord: 'ثَوَاب',
      exampleAyah: 'فَآتَاهُمُ اللَّهُ ثَوَابَ الدُّنْيَا',
      exampleSurah: 'آل عمران: ١٤٨',
    ),
    ArabicLetter(
      letter: 'ج',
      nameAr: 'جِيم',
      nameEn: 'Jeem',
      isolated: 'ج',
      initial: 'جـ',
      medial: 'ـجـ',
      finalForm: 'ـج',
      makhrajAr: 'وسط اللسان مع ما يحاذيه من الحنك الأعلى',
      makhrajEn: 'Center of tongue against the roof of the mouth (hard palate)',
      exampleWord: 'جَنَّات',
      exampleAyah: 'إِنَّ لِلْمُتَّقِينَ مَفَازاً حَدَائِقَ وَأَعْنَاباً',
      exampleSurah: 'النبأ: ٣١',
    ),
    ArabicLetter(
      letter: 'ح',
      nameAr: 'حَاء',
      nameEn: 'Haa',
      isolated: 'ح',
      initial: 'حـ',
      medial: 'ـحـ',
      finalForm: 'ـح',
      makhrajAr: 'وسط الحلق',
      makhrajEn: 'Middle of the throat',
      exampleWord: 'حَمْد',
      exampleAyah: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
      exampleSurah: 'الفاتحة: ٢',
    ),
    ArabicLetter(
      letter: 'خ',
      nameAr: 'خَاء',
      nameEn: 'Khaa',
      isolated: 'خ',
      initial: 'خـ',
      medial: 'ـخـ',
      finalForm: 'ـخ',
      makhrajAr: 'أدنى الحلق مما يلي الفم',
      makhrajEn: 'Top of throat closest to mouth',
      exampleWord: 'خَيْر',
      exampleAyah: 'لَيْلَةُ الْقَدْرِ خَيْرٌ مِّنْ أَلْفِ شَهْرٍ',
      exampleSurah: 'القدر: ٣',
    ),
    ArabicLetter(
      letter: 'د',
      nameAr: 'دَال',
      nameEn: 'Daal',
      isolated: 'د',
      initial: 'د',
      medial: 'ـد',
      finalForm: 'ـد',
      makhrajAr: 'طرف اللسان مع أصول الثنايا العليا',
      makhrajEn: 'Tip of tongue against roots of upper incisors',
      exampleWord: 'دِين',
      exampleAyah: 'مَالِكِ يَوْمِ الدِّينِ',
      exampleSurah: 'الفاتحة: ٤',
    ),
    ArabicLetter(
      letter: 'ذ',
      nameAr: 'ذَال',
      nameEn: 'Dhaal',
      isolated: 'ذ',
      initial: 'ذ',
      medial: 'ـذ',
      finalForm: 'ـذ',
      makhrajAr: 'طرف اللسان مع أطراف الثنايا العليا',
      makhrajEn: 'Tip of tongue touching edges of upper teeth',
      exampleWord: 'ذِكْر',
      exampleAyah: 'إِنَّا نَحْنُ نَزَّلْنَا الذِّكْرَ',
      exampleSurah: 'الحجر: ٩',
    ),
    ArabicLetter(
      letter: 'ر',
      nameAr: 'رَاء',
      nameEn: 'Raa',
      isolated: 'ر',
      initial: 'ر',
      medial: 'ـر',
      finalForm: 'ـر',
      makhrajAr: 'طرف اللسان مائلاً إلى ظهره مع ما يحاذيه من اللثة',
      makhrajEn: 'Tip of tongue with slight curve against upper gum',
      exampleWord: 'رَحْمَة',
      exampleAyah: 'وَرَحْمَتِي وَسِعَتْ كُلَّ شَيْءٍ',
      exampleSurah: 'الأعراف: ١٥٦',
    ),
    ArabicLetter(
      letter: 'ز',
      nameAr: 'زَاي',
      nameEn: 'Zaay',
      isolated: 'ز',
      initial: 'ز',
      medial: 'ـز',
      finalForm: 'ـز',
      makhrajAr: 'طرف اللسان مع ما بين الثنايا العليا والسفلى',
      makhrajEn: 'Tip of tongue just above lower teeth',
      exampleWord: 'زَكَاة',
      exampleAyah: 'وَأَقِيمُوا الصَّلَاةَ وَآتُوا الزَّكَاةَ',
      exampleSurah: 'البقرة: ٤٣',
    ),
    ArabicLetter(
      letter: 'س',
      nameAr: 'سِين',
      nameEn: 'Seen',
      isolated: 'س',
      initial: 'سـ',
      medial: 'ـسـ',
      finalForm: 'ـس',
      makhrajAr: 'طرف اللسان مع ما بين الثنايا العليا والسفلى (حرف صفير)',
      makhrajEn: 'Tip of tongue at lower front teeth with whistling sound',
      exampleWord: 'سَلَام',
      exampleAyah: 'سَلَامٌ هِيَ حَتَّىٰ مَطْلَعِ الْفَجْرِ',
      exampleSurah: 'القدر: ٥',
    ),
    ArabicLetter(
      letter: 'ش',
      nameAr: 'شِين',
      nameEn: 'Sheen',
      isolated: 'ش',
      initial: 'شـ',
      medial: 'ـشـ',
      finalForm: 'ـش',
      makhrajAr: 'وسط اللسان مع ما يحاذيه من الحنك الأعلى (حرف تفشي)',
      makhrajEn: 'Center of tongue against palate with sound diffusion',
      exampleWord: 'شَمْس',
      exampleAyah: 'وَالشَّمْسِ وَضُحَاهَا',
      exampleSurah: 'الشمس: ١',
    ),
    ArabicLetter(
      letter: 'ص',
      nameAr: 'صَاد',
      nameEn: 'Saad',
      isolated: 'ص',
      initial: 'صـ',
      medial: 'ـصـ',
      finalForm: 'ـص',
      makhrajAr: 'طرف اللسان مع ما بين الثنايا العليا والسفلى (مفخم مستعلٍ)',
      makhrajEn: 'Tip of tongue near lower teeth, elevated with full resonance',
      exampleWord: 'صِرَاط',
      exampleAyah: 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
      exampleSurah: 'الفاتحة: ٦',
    ),
    ArabicLetter(
      letter: 'ض',
      nameAr: 'ضَاد',
      nameEn: 'Daad',
      isolated: 'ض',
      initial: 'ضـ',
      medial: 'ـضـ',
      finalForm: 'ـض',
      makhrajAr: 'إحدى حافتي اللسان أو كلتاهما مع ما يحاذيها من الأضراس العليا',
      makhrajEn: 'Side edges of tongue pressed against upper molars (unique to Arabic)',
      exampleWord: 'ضُحَى',
      exampleAyah: 'وَالضُّحَىٰ وَاللَّيْلِ إِذَا سَجَىٰ',
      exampleSurah: 'الضحى: ١-٢',
    ),
    ArabicLetter(
      letter: 'ط',
      nameAr: 'طَاء',
      nameEn: 'Taa',
      isolated: 'ط',
      initial: 'طـ',
      medial: 'ـطـ',
      finalForm: 'ـط',
      makhrajAr: 'طرف اللسان مع أصول الثنايا العليا (حرف إطباق وقلقلة)',
      makhrajEn: 'Tip of tongue with roots of upper incisors (strongest velarized letter)',
      exampleWord: 'طَيِّب',
      exampleAyah: 'وَكُلُوا مِمَّا رَزَقَكُمُ اللَّهُ حَلَالاً طَيِّباً',
      exampleSurah: 'المائدة: ٨٨',
    ),
    ArabicLetter(
      letter: 'ظ',
      nameAr: 'ظَاء',
      nameEn: 'Dhaa',
      isolated: 'ظ',
      initial: 'ظـ',
      medial: 'ـظـ',
      finalForm: 'ـظ',
      makhrajAr: 'طرف اللسان مع أطراف الثنايا العليا مع الاستعلاء والإطباق',
      makhrajEn: 'Tip of tongue touching edges of upper teeth with velarization',
      exampleWord: 'ظِلّ',
      exampleAyah: 'فِي سِدْرٍ مَّخْضُودٍ وَطَلْحٍ مَّنضُودٍ وَظِلٍّ مَّمْدُودٍ',
      exampleSurah: 'الواقعة: ٢٨-٣٠',
    ),
    ArabicLetter(
      letter: 'ع',
      nameAr: 'عَيْن',
      nameEn: 'Ayn',
      isolated: 'ع',
      initial: 'عـ',
      medial: 'ـعـ',
      finalForm: 'ـع',
      makhrajAr: 'وسط الحلق',
      makhrajEn: 'Middle of throat (pharyngeal constriction)',
      exampleWord: 'عَلِيم',
      exampleAyah: 'وَاللَّهُ بِمَا تَعْمَلُونَ عَلِيمٌ',
      exampleSurah: 'البقرة: ٢٨٣',
    ),
    ArabicLetter(
      letter: 'غ',
      nameAr: 'غَيْن',
      nameEn: 'Ghayn',
      isolated: 'غ',
      initial: 'غـ',
      medial: 'ـغـ',
      finalForm: 'ـغ',
      makhrajAr: 'أدنى الحلق مما يلي الفم (مفخم)',
      makhrajEn: 'Upper throat near uvula with soft fricative sound',
      exampleWord: 'غَفُور',
      exampleAyah: 'إِنَّ اللَّهَ غَفُورٌ رَّحِيمٌ',
      exampleSurah: 'البقرة: ١٧٣',
    ),
    ArabicLetter(
      letter: 'ف',
      nameAr: 'فَاء',
      nameEn: 'Faa',
      isolated: 'ف',
      initial: 'فـ',
      medial: 'ـفـ',
      finalForm: 'ـف',
      makhrajAr: 'بطن الشفة السفلى مع أطراف الثنايا العليا',
      makhrajEn: 'Inside of lower lip against edges of upper incisors',
      exampleWord: 'فَجْر',
      exampleAyah: 'وَالْفَجْرِ وَلَيَالٍ عَشْرٍ',
      exampleSurah: 'الفجر: ١-٢',
    ),
    ArabicLetter(
      letter: 'ق',
      nameAr: 'قَاف',
      nameEn: 'Qaaf',
      isolated: 'ق',
      initial: 'قـ',
      medial: 'ـقـ',
      finalForm: 'ـق',
      makhrajAr: 'أقصى اللسان مع ما يحاذيه من الحنك اللحمي (حرف قلقلة)',
      makhrajEn: 'Extreme back of tongue against soft palate (uvular stop)',
      exampleWord: 'قُرْآن',
      exampleAyah: 'إِنَّ هَٰذَا الْقُرْآنَ يَهْدِي لِلَّتِي هِيَ أَقْوَمُ',
      exampleSurah: 'الإسراء: ٩',
    ),
    ArabicLetter(
      letter: 'ك',
      nameAr: 'كَاف',
      nameEn: 'Kaaf',
      isolated: 'ك',
      initial: 'كـ',
      medial: 'ـكـ',
      finalForm: 'ـك',
      makhrajAr: 'أقصى اللسان تحت مخرج القاف قليلاً مع الحنك العظمي',
      makhrajEn: 'Back of tongue just forward of the Qaaf position against hard palate',
      exampleWord: 'كِتَاب',
      exampleAyah: 'ذَٰلِكَ الْكِتَابُ لَا رَيْبَ ۛ فِيهِ',
      exampleSurah: 'البقرة: ٢',
    ),
    ArabicLetter(
      letter: 'ل',
      nameAr: 'لاَم',
      nameEn: 'Laam',
      isolated: 'ل',
      initial: 'لـ',
      medial: 'ـلـ',
      finalForm: 'ـل',
      makhrajAr: 'أدنى حافة اللسان إلى منتهاها مع لثة الثنايا العليا',
      makhrajEn: 'Front edges of tongue against upper gums',
      exampleWord: 'لَيْل',
      exampleAyah: 'وَاللَّيْلِ إِذَا يَغْشَىٰ',
      exampleSurah: 'الليل: ١',
    ),
    ArabicLetter(
      letter: 'م',
      nameAr: 'مِيم',
      nameEn: 'Meem',
      isolated: 'م',
      initial: 'مـ',
      medial: 'ـمـ',
      finalForm: 'ـم',
      makhrajAr: 'انطباق الشفتين مع غنة من الخيشوم',
      makhrajEn: 'Lips closed together accompanied by nasal resonance',
      exampleWord: 'مُؤْمِن',
      exampleAyah: 'قَدْ أَفْلَحَ الْمُؤْمِنُونَ',
      exampleSurah: 'المؤمنون: ١',
    ),
    ArabicLetter(
      letter: 'ن',
      nameAr: 'نُون',
      nameEn: 'Noon',
      isolated: 'ن',
      initial: 'نـ',
      medial: 'ـنـ',
      finalForm: 'ـن',
      makhrajAr: 'طرف اللسان مع لثة الثنايا العليا تحت مخرج اللام مع غنة',
      makhrajEn: 'Tip of tongue against upper gums accompanied by nasal ghunnah',
      exampleWord: 'نُور',
      exampleAyah: 'اللَّهُ نُورُ السَّمَاوَاتِ وَالْأَرْضِ',
      exampleSurah: 'النور: ٣٥',
    ),
    ArabicLetter(
      letter: 'ه',
      nameAr: 'هَاء',
      nameEn: 'Haa (soft)',
      isolated: 'ه',
      initial: 'هـ',
      medial: 'ـهـ',
      finalForm: 'ـه',
      makhrajAr: 'أقصى الحلق مما يلي الصدر',
      makhrajEn: 'Deepest part of throat closest to chest',
      exampleWord: 'هُدَى',
      exampleAyah: 'هُدًى لِّلْمُتَّقِينَ',
      exampleSurah: 'البقرة: ٢',
    ),
    ArabicLetter(
      letter: 'و',
      nameAr: 'وَاو',
      nameEn: 'Waaw',
      isolated: 'و',
      initial: 'و',
      medial: 'ـو',
      finalForm: 'ـو',
      makhrajAr: 'انضمام الشفتين مع فرجة يسيرة',
      makhrajEn: 'Rounding of both lips leaving a small opening',
      exampleWord: 'وَاحِد',
      exampleAyah: 'وَإِلَٰهُكُمْ إِلَٰهٌ وَاحِدٌ',
      exampleSurah: 'البقرة: ١٦٣',
    ),
    ArabicLetter(
      letter: 'ي',
      nameAr: 'يَاء',
      nameEn: 'Yaa',
      isolated: 'ي',
      initial: 'يـ',
      medial: 'ـيـ',
      finalForm: 'ـي',
      makhrajAr: 'وسط اللسان مع ما يحاذيه من الحنك الأعلى',
      makhrajEn: 'Center of tongue against hard palate',
      exampleWord: 'يَقِين',
      exampleAyah: 'وَاعْبُدْ رَبَّكَ حَتَّىٰ يَأْتِيَكَ الْيَقِينُ',
      exampleSurah: 'الحجر: ٩٩',
    ),
  ];

  static const List<TajweedRuleItem> _noonRules = [
    TajweedRuleItem(
      titleAr: '١. الإظهار الحلقي',
      titleEn: '1. Izhar Halqi (Clear Pronunciation)',
      descriptionAr: 'نطق النون الساكنة أو التنوين بوضوح تام دون غنة زائدة عند ملاقاة أحد حروف الحلق الستة.',
      descriptionEn: 'Pronouncing the Nun Sakinah or Tanween clearly without nasal lengthening when followed by throat letters.',
      lettersAr: 'ء، هـ، ع، ح، غ، خ (أخي هاك علماً حازه غير خاسر)',
      examplesAr: ['مَنْ آمَنَ', 'مِنْ هَادٍ', 'أَنْعَمْتَ', 'عَلِيمٌ حَكِيمٌ'],
    ),
    TajweedRuleItem(
      titleAr: '٢. الإدغام',
      titleEn: '2. Idgham (Merging)',
      descriptionAr: 'دمج النون الساكنة أو التنوين في الحرف التالي بحيث يصيران حرفاً واحداً مشدداً، وينقسم إلى: بغنة (ينمو) وبغير غنة (ل، ر).',
      descriptionEn: 'Merging the Nun Sakinah or Tanween into the subsequent letter: with Ghunnah (Y, N, M, W) or without Ghunnah (L, R).',
      lettersAr: 'ي، ر، م، ل، و، ن (يرملون)',
      examplesAr: ['مَن يَقُولُ (بغنة)', 'مِن وَالٍ (بغنة)', 'مِن رَّبِّهِمْ (بغير غنة)', 'هُدًى لِّلْمُتَّقِينَ (بغير غنة)'],
    ),
    TajweedRuleItem(
      titleAr: '٣. الإقلاب',
      titleEn: '3. Iqlab (Conversion)',
      descriptionAr: 'قلب النون الساكنة أو التنوين ميماً مخفاة بغنة عند ملاقاة حرف الباء، ويكتب في المصحف ميم صغيرة قائمة (مـ).',
      descriptionEn: 'Converting Nun Sakinah or Tanween into a concealed Meem with Ghunnah when followed by Baa.',
      lettersAr: 'ب',
      examplesAr: ['مِن بَعْدِ', 'أَنبِئْهُم', 'سَمِيعٌ بَصِيرٌ'],
    ),
    TajweedRuleItem(
      titleAr: '٤. الإخفاء الحقيقي',
      titleEn: '4. Ikhfa Haqiqi (Concealment)',
      descriptionAr: 'نطق النون الساكنة أو التنوين بصفة بين الإظهار والإدغام عارٍ عن التشديد مع بقاء الغنة عند باقي الحروف الـ ١٥.',
      descriptionEn: 'Pronouncing Nun Sakinah or Tanween between Izhar and Idgham with nasal resonance on the remaining 15 letters.',
      lettersAr: 'ص، ذ، ث، ك، ج، ش، ق، س، د، ط، ز، ف، ت، ض، ظ (صف ذا ثنا كم جاد شخص قد سما...)',
      examplesAr: ['مِن صَلَاتِهِمْ', 'مَن كَانَ', 'أَنفُسَكُمْ', 'عَذَاباً شَدِيداً'],
    ),
  ];

  static const List<TajweedRuleItem> _otherRules = [
    TajweedRuleItem(
      titleAr: 'القلقلة ومراتبها',
      titleEn: 'Qalqalah (Vibration / Echo)',
      descriptionAr: 'اضطراب مخرج الحرف عند النطق به ساكناً حتى يُسمع له نبرة قوية. حروفها خمسة: (قطب جد). ومراتبها: أكبر عند المشدد الموقوف عليه، وكبرى عند الساكن الموقوف عليه، وصغرى في وسط الكلمة أو الكلام.',
      descriptionEn: 'An echoing or bouncing sound produced when one of the five Qalqalah letters is in a state of Sukoon.',
      lettersAr: 'ق، ط، ب، ج، د (قُطْبُ جَدٍّ)',
      examplesAr: ['وَتَبَّ (أكبر)', 'الْفَلَقِ (كبرى)', 'يَجْعَلْ (صغرى)', 'أَبْصَارِهِمْ (صغرى)'],
    ),
    TajweedRuleItem(
      titleAr: 'أحكام الميم الساكنة',
      titleEn: 'Rules of Meem Sakinah',
      descriptionAr: 'لها ثلاثة أحكام: الإخفاء الشفوي عند الباء (تَرْمِيهِم بِحِجَارَةٍ)، وإدغام المتماثلين عند الميم (لَهُم مَّا يَشَاءُونَ)، والإظهار الشفوي عند باقي الحروف الـ ٢٦ (هُمْ فِيهَا).',
      descriptionEn: 'Three rules: Ikhfa Shafawi before Baa, Idgham Mutamathilayn before Meem, and Izhar Shafawi before remaining 26 letters.',
      lettersAr: 'ب (إخفاء شفوي) / م (إدغام مثلين) / بقية الحروف (إظهار شفوي)',
      examplesAr: ['تَرْمِيهِم بِحِجَارَةٍ', 'أَمْ مَّنْ', 'أَنْعَمْتَ عَلَيْهِمْ'],
    ),
    TajweedRuleItem(
      titleAr: 'المدود الرئيسية',
      titleEn: 'Primary Madd (Prolongation)',
      descriptionAr: 'المد الأصلي (الطبيعي): يمد حركتين (قَالَ، قِيلَ، يَقُولُ). المد الفرعي المتصل: حرف المد وهمزة في كلمة واحدة يمد ٤-٥ حركات (السَّمَاءِ). المنفصل: حرف المد في كلمة والهمزة في أول التالية يمد ٤-٥ حركات (بِمَا أُنزِلَ). اللازم: حرف المد بعده ساكن أصلي أو مشدد يمد ٦ حركات لزوماً (الضَّالِّينَ).',
      descriptionEn: 'Natural Madd (2 counts). Connected Madd (4-5 counts). Separated Madd (4-5 counts). Compulsory Madd (6 counts).',
      lettersAr: 'ا (المفتوح ما قبلها)، و (المضموم ما قبلها)، ي (المكسور ما قبلها)',
      examplesAr: ['قَالَ (طبيعي)', 'جَاءَ (متصل ٤-٥)', 'فِي أَنفُسِكُمْ (منفصل ٤-٥)', 'الْحَاقَّةُ (لازم ٦)'],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'الحروف والتجويد' : 'Arabic Alphabet & Tajweed'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: isDark ? AppColors.gold : AppColors.tealPrimary,
          labelColor: isDark ? AppColors.gold : AppColors.tealPrimary,
          unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          tabs: [
            Tab(
              icon: const Icon(Icons.spellcheck, size: 20),
              text: isArabic ? 'الحروف ومخارجها' : 'Alphabet & Articulation',
            ),
            Tab(
              icon: const Icon(Icons.menu_book, size: 20),
              text: isArabic ? 'أحكام التجويد' : 'Tajweed Rules',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLettersTab(context, isArabic, isDark),
          _buildTajweedTab(context, isArabic, isDark),
        ],
      ),
    );
  }

  Widget _buildLettersTab(BuildContext context, bool isArabic, bool isDark) {
    final filtered = _letters.where((l) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase().trim();
      return l.letter.contains(q) ||
          l.nameAr.contains(q) ||
          l.nameEn.toLowerCase().contains(q) ||
          l.makhrajAr.contains(q);
    }).toList();

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: AppSearchField(
            controller: _searchController,
            hintText: isArabic ? 'ابحث عن حرف أو مخرج...' : 'Search letter or articulation...',
            onChanged: (val) => setState(() => _searchQuery = val),
            onClear: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
            },
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            isArabic
                ? 'المصادر التعليمية: مخارج الحروف مستمدة من المقدمة الجزرية، وقواعد التجويد مستمدة من تحفة الأطفال (تراث عام).'
                : 'Educational Reference: Articulation points derived from Al-Jazariyyah; Tajweed rules from Tuhfat al-Atfal (Classical Public Domain).',
            style: AppTypography.caption(context).copyWith(
              fontSize: 10,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 6),

        // Grid of letters
        Expanded(
          child: filtered.isEmpty
              ? AppStateWidget.empty(
                  title: isArabic ? 'لم يتم العثور على نتائج' : 'No letters found',
                  message: isArabic
                      ? 'جرب البحث باسم الحرف أو مخرجه'
                      : 'Try searching by letter name or articulation',
                )
              : GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: AppSpacing.sm,
                    crossAxisSpacing: AppSpacing.sm,
                    childAspectRatio: 0.95,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, idx) {
                    final item = filtered[idx];
                    return InkWell(
                      onTap: () => _showLetterDetails(context, item, isArabic, isDark),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface(context),
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          border: Border.all(
                            color: AppColors.cardBorder(context),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.letter,
                        style: AppTypography.quranVerse(context).copyWith(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isArabic ? item.nameAr : item.nameEn,
                        style: AppTypography.bodySmall(context).copyWith(
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.initial} ${item.medial} ${item.finalForm}',
                        style: AppTypography.bodySmall(context).copyWith(
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showLetterDetails(
    BuildContext context,
    ArabicLetter letter,
    bool isArabic,
    bool isDark,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceSubtle : AppColors.tealPrimary.withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    letter.letter,
                    style: AppTypography.quranVerse(context).copyWith(
                      fontSize: 34,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? letter.nameAr : letter.nameEn,
                        style: AppTypography.headlineMedium(context),
                      ),
                      Text(
                        isArabic ? 'الحرف وصوره ومخرجه الصحيح' : 'Forms & Articulation Point',
                        style: AppTypography.bodySmall(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Positional forms row
            Text(
              isArabic ? 'أشكال الحرف في الكلمة:' : 'Positional Forms:',
              style: AppTypography.titleMedium(context).copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                _buildFormTile(context, isArabic ? 'معزول' : 'Isolated', letter.isolated, isDark),
                _buildFormTile(context, isArabic ? 'بداية' : 'Initial', letter.initial, isDark),
                _buildFormTile(context, isArabic ? 'وسط' : 'Medial', letter.medial, isDark),
                _buildFormTile(context, isArabic ? 'نهاية' : 'Final', letter.finalForm, isDark),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Makhraj section
            Text(
              isArabic ? 'مخرج الحرف:' : 'Point of Articulation (Makhraj):',
              style: AppTypography.titleMedium(context).copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isArabic ? letter.makhrajAr : letter.makhrajEn,
              style: AppTypography.bodyMedium(context).copyWith(height: 1.5),
            ),
            const SizedBox(height: AppSpacing.md),

            // Quran example
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceSubtle : AppColors.tealPrimary.withAlpha(15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? AppColors.gold.withAlpha(50) : AppColors.tealPrimary.withAlpha(40),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isArabic ? 'شاهد من القرآن الكريم:' : 'Quranic Example:',
                    style: AppTypography.titleMedium(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    letter.exampleAyah,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: AppTypography.quranVerse(context).copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${isArabic ? "سورة" : "Surah"} ${letter.exampleSurah}',
                    textAlign: isArabic ? TextAlign.left : TextAlign.right,
                    style: AppTypography.bodySmall(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }

  Widget _buildFormTile(BuildContext context, String label, String glyph, bool isDark) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceSubtle : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              glyph,
              style: AppTypography.quranVerse(context).copyWith(
                fontSize: 22,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTypography.bodySmall(context).copyWith(
                fontSize: 10,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTajweedTab(BuildContext context, bool isArabic, bool isDark) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        // Section 1: Noon Sakinah & Tanween
        AppSectionHeader(
          title: isArabic ? 'أحكام النون الساكنة والتنوين' : 'Rules of Nun Sakinah & Tanween',
          icon: Icons.auto_stories,
        ),
        ..._noonRules.map((rule) => _buildTajweedCard(context, rule, isArabic, isDark)),

        const SizedBox(height: AppSpacing.md),

        // Section 2: Qalqalah, Meem Sakinah, Madd
        AppSectionHeader(
          title: isArabic ? 'القلقلة والميم الساكنة والمدود' : 'Qalqalah, Meem Sakinah & Madd',
          icon: Icons.record_voice_over,
        ),
        ..._otherRules.map((rule) => _buildTajweedCard(context, rule, isArabic, isDark)),
      ],
    );
  }

  Widget _buildTajweedCard(BuildContext context, TajweedRuleItem rule, bool isArabic, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic ? rule.titleAr : rule.titleEn,
              style: AppTypography.bodyMedium(context).copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              isArabic ? rule.descriptionAr : rule.descriptionEn,
              style: AppTypography.bodyMedium(context).copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Letters indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceSubtle : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Text(
                    isArabic ? 'الحروف: ' : 'Letters: ',
                    style: AppTypography.bodyMedium(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      rule.lettersAr,
                      style: AppTypography.bodySmall(context).copyWith(
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Examples
            Text(
              isArabic ? 'أمثلة قرآنية:' : 'Quranic Examples:',
              style: AppTypography.labelSmall(context).copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: rule.examplesAr.map((ex) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.gold.withAlpha(20)
                        : AppColors.tealPrimary.withAlpha(20),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    ex,
                    style: AppTypography.quranVerse(context).copyWith(
                      fontSize: 16,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
