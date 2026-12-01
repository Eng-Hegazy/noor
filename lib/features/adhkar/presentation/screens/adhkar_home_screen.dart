import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../data/models/hadeethenc_entry.dart';
import '../../../../data/repositories/hadeethenc_supplications_repository.dart';
import '../../../hadith/presentation/widgets/hadeethenc_detail_sheet.dart';

class DhikrEntry {
  const DhikrEntry({
    required this.id,
    required this.arabicText,
    required this.transliteration,
    required this.translation,
    required this.targetCount,
    required this.attribution,
    this.licensedTranslation,
    this.hadeethencId,
  });

  final String id;
  final String arabicText;
  final String transliteration;
  final String translation;
  final int targetCount;
  final String attribution;
  final String? licensedTranslation;
  final String? hadeethencId;
}

enum AdhkarCategory {
  all,
  morning,
  evening,
  postPrayer,
  sleep,
  waking,
  hadeethenc,
}

/// The production Remembrance (Adhkar) hub screen with persistent counters and primary citations.
class AdhkarHomeScreen extends ConsumerStatefulWidget {
  const AdhkarHomeScreen({super.key});

  @override
  ConsumerState<AdhkarHomeScreen> createState() => _AdhkarHomeScreenState();
}

class _AdhkarHomeScreenState extends ConsumerState<AdhkarHomeScreen> {
  AdhkarCategory _selectedCategory = AdhkarCategory.all;
  final Map<String, int> _counts = {};

  static const List<DhikrEntry> _morningAdhkar = [
    DhikrEntry(
      id: 'm1',
      arabicText:
          'قُلْ هُوَ اللَّهُ أَحَدٌ، وَالمُعَوِّذَتَيْنِ (الفَلَق وَالنَّاسِ) حِينَ تُمْسِي وَحِينَ تُصْبِحُ ثَلَاثَ مَرَّاتٍ تَكْفِيكَ مِنْ كُلِّ شَيْءٍ.',
      transliteration:
          "Qul Huwallahu Ahad, wal-Mu'awwidhatayni (al-Falaq wan-Nas) heena tumsee waheena tusbih thalatha marratin takfeeka min kulli shay'.",
      translation:
          'Recite: {Say: "He is Allah, the One"} and Al-Mu\'awwidhatān (Surat al-Falaq and Surat an-Nās) thrice in the evening and the morning, they will suffice you against everything.',
      licensedTranslation:
          'Recite: {Say: "He is Allah, the One"} and Al-Mu\'awwidhatān (Surat al-Falaq and Surat an-Nās) thrice in the evening and the morning, they will suffice you against everything.',
      hadeethencId: '6082',
      targetCount: 3,
      attribution: 'Sunan Abi Dawood 5082, Jami` at-Tirmidhi 3575',
    ),
    DhikrEntry(
      id: 'm2',
      arabicText:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ لَكَ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
      transliteration:
          "Allahumma Anta Rabbi la ilaha illa Ant, khalaqtani wa ana 'abduk, wa ana 'ala 'ahdika wa wa'dika mastata't, a'udhu bika min sharri ma sana't, aboo'u laka bini'matika 'alayya, wa aboo'u laka bidhanbi faghfir li fa-innahu la yaghfirudh-dhunooba illa Ant.",
      translation: '',
      licensedTranslation:
          'O Allah, You are my Lord. You created me, and I am Your slave. I will remain faithful to Your covenant and promise as much as possible. I seek refuge with You from the evil of what I have done. I acknowledge Your favor upon me, and I admit my sin. So, forgive me. Indeed, none can forgive sins but You.',
      hadeethencId: '5503',
      targetCount: 1,
      attribution: 'Sahih al-Bukhari 6306 (Sayyid al-Istighfar)',
    ),
    DhikrEntry(
      id: 'm3',
      arabicText: 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ.',
      transliteration:
          'Allahumma bika asbahna, wa bika amsayna, wa bika nahya, wa bika namoot, wa ilaykan-nushoor.',
      translation: '',
      licensedTranslation:
          'O Allah, by You we have reached the morning, and by You we have reached the evening; by You we live, and by You we die, and to You is the Resurrection.',
      hadeethencId: '5490',
      targetCount: 1,
      attribution: 'Jami` at-Tirmidhi 3391, Sunan Abi Dawood 5068',
    ),
    DhikrEntry(
      id: 'm4',
      arabicText:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ، وَهُوَ السَّمِيعُ الْعَلِيمُ.',
      transliteration:
          "Bismillahil-ladhi la yadurru ma'as-mihi shay'un fil-ardi wa la fis-sama'i wa Huwas-Sami'ul-'Aleem.",
      translation: '',
      licensedTranslation:
          'In the name of Allah, with Whose name nothing in the earth or the heaven can cause harm, and He is the All-Hearing, the All-Knowing.',
      hadeethencId: '6093',
      targetCount: 3,
      attribution: 'Sunan Abi Dawood 5088, Jami` at-Tirmidhi 3388',
    ),
    DhikrEntry(
      id: 'm5',
      arabicText: 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا.',
      transliteration:
          "Radeetu billahi Rabba, wa bil-Islami deena, wa bi-Muhammadin sallallahu 'alayhi wa sallama Nabiyya.",
      translation: '',
      licensedTranslation:
          'I am pleased with Allah as a Lord, with Islam as a religion, and with Muhammad as a Messenger.',
      hadeethencId: '65906',
      targetCount: 3,
      attribution: 'Sunan Abi Dawood 5072, Jami` at-Tirmidhi 3389',
    ),
    DhikrEntry(
      id: 'm6',
      arabicText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ: عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ.',
      transliteration:
          "Subhan-Allahi wa bihamdihi: 'adada khalqihi, wa rida nafsihi, wa zinata 'arshihi, wa midada kalimatih.",
      translation: '',
      licensedTranslation:
          'Glory be to Allah and all praise is due to Him by the number of His creation, by His own pleasure, by the weight of His Throne, and by the ink of His words.',
      hadeethencId: '5508',
      targetCount: 3,
      attribution: 'Sahih Muslim 2726',
    ),
    DhikrEntry(
      id: 'm7',
      arabicText:
          'أَحَبُّ إِلَيَّ مِمَّا طَلَعَتْ عَلَيْهِ الشَّمْسُ: سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَٰهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ.',
      transliteration:
          "Ahabbu ilayya mimma tala'at 'alayhish-shams: SubhanAllahi, wal-hamdu lillahi, wa la ilaha illallahu, wallahu Akbar.",
      translation:
          'To say "Glory be to Allah, praise be to Allah, there is no god but Allah, and Allah is the Most Great" is more beloved to me than everything upon which the sun rises.',
      licensedTranslation:
          'To say "Glory be to Allah, praise be to Allah, there is no god but Allah, and Allah is the Most Great" is more beloved to me than everything upon which the sun rises.',
      hadeethencId: '6211',
      targetCount: 1,
      attribution: 'Sahih Muslim 2695',
    ),
    DhikrEntry(
      id: 'm8',
      arabicText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.',
      transliteration: 'Subhan-Allahi wa bihamdihi.',
      translation: '',
      licensedTranslation:
          'Glory and praise be to Allah (Subhān Allāhi wa bihamdihi).',
      hadeethencId: '5507',
      targetCount: 100,
      attribution: 'Sahih al-Bukhari 6405, Sahih Muslim 2692',
    ),
  ];

  static const List<DhikrEntry> _eveningAdhkar = [
    DhikrEntry(
      id: 'e1',
      arabicText:
          'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ. رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ.',
      transliteration:
          "Amsayna wa-amsal-mulku lillah, wal-hamdu lillah, la ilaha illallahu wahdahu la shareeka lah, lahul-mulku wa lahul-hamdu wa huwa 'ala kulli shay'in qadeer. Rabbi as'aluka khayra ma fi hadhihil-laylati wa khayra ma ba'daha...",
      translation: '',
      licensedTranslation:
          'The evening has reached, and all the dominion belongs to Allah and praise be to Allah. There is no god but Allah, alone with no partner. To Him belongs the dominion, and to Him belongs praise, and He is Omnipotent over all things. My Lord, I ask You for the good of this night and the good of what follows it...',
      hadeethencId: '3008',
      targetCount: 1,
      attribution: 'Sahih Muslim 2723',
    ),
    DhikrEntry(
      id: 'e2',
      arabicText:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ لَكَ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
      transliteration:
          "Allahumma Anta Rabbi la ilaha illa Ant, khalaqtani wa ana 'abduk, wa ana 'ala 'ahdika wa wa'dika mastata't...",
      translation: '',
      licensedTranslation:
          'O Allah, You are my Lord. You created me, and I am Your slave. I will remain faithful to Your covenant and promise as much as possible. I seek refuge with You from the evil of what I have done. I acknowledge Your favor upon me, and I admit my sin. So, forgive me. Indeed, none can forgive sins but You.',
      hadeethencId: '5503',
      targetCount: 1,
      attribution: 'Sahih al-Bukhari 6306 (Sayyid al-Istighfar)',
    ),
    DhikrEntry(
      id: 'e3',
      arabicText: 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ.',
      transliteration:
          'Allahumma bika amsayna, wa bika asbahna, wa bika nahya, wa bika namoot, wa ilaykal-maseer.',
      translation: '',
      licensedTranslation:
          'By You we have reached the evening, and by You we have reached the morning, by You we live, and by You we die, and to You is the final destination.',
      hadeethencId: '5490',
      targetCount: 1,
      attribution: 'Jami` at-Tirmidhi 3391',
    ),
    DhikrEntry(
      id: 'e4',
      arabicText: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.',
      transliteration: "A'udhu bi-kalimatil-lahit-tammati min sharri ma khalaq.",
      translation: '',
      licensedTranslation:
          'I seek refuge in the perfect words of Allah from the evil of what He has created.',
      hadeethencId: '5932',
      targetCount: 3,
      attribution: 'Sahih Muslim 2709',
    ),
    DhikrEntry(
      id: 'e5',
      arabicText:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ، وَهُوَ السَّمِيعُ الْعَلِيمُ.',
      transliteration:
          "Bismillahil-ladhi la yadurru ma'as-mihi shay'un fil-ardi wa la fis-sama'i wa Huwas-Sami'ul-'Aleem.",
      translation: '',
      licensedTranslation:
          'In the name of Allah, with Whose name nothing in the earth or the heaven can cause harm, and He is the All-Hearing, the All-Knowing.',
      hadeethencId: '6093',
      targetCount: 3,
      attribution: 'Sunan Abi Dawood 5088, Jami` at-Tirmidhi 3388',
    ),
    DhikrEntry(
      id: 'e6',
      arabicText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.',
      transliteration: 'Subhan-Allahi wa bihamdihi.',
      translation: '',
      licensedTranslation:
          'Glory and praise be to Allah (Subhān Allāhi wa bihamdihi).',
      hadeethencId: '5507',
      targetCount: 100,
      attribution: 'Sahih al-Bukhari 6405, Sahih Muslim 2692',
    ),
  ];

  static const List<DhikrEntry> _postPrayerAdhkar = [
    DhikrEntry(
      id: 'p1',
      arabicText:
          'أَسْتَغْفِرُ اللَّهَ، أَسْتَغْفِرُ اللَّهَ، أَسْتَغْفِرُ اللَّهَ. اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.',
      transliteration: 'Astaghfirullah (x3). Allahumma Antas-Salamu wa minkas-salam, tabarakta ya Dhal-Jalali wal-Ikram.',
      translation: '',
      licensedTranslation:
          'I seek forgiveness from Allah, I seek forgiveness from Allah. O Allah, You are As-Salām (peace, perfection), and as-salām comes from You. Blessed are You, O Possessor of Glory and Honor.',
      hadeethencId: '10947',
      targetCount: 1,
      attribution: 'Sahih Muslim 591',
    ),
    DhikrEntry(
      id: 'p2',
      arabicText:
          'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ، اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ، وَلَا مُعْطِيَ لِمَا مَنَعْتَ، وَلَا يَنْفَعُ ذَا الْجَدِّ مِنْكَ الْجَدُّ.',
      transliteration:
          "La ilaha illallahu wahdahu la shareeka lah, lahul-mulku wa lahul-hamdu wa huwa 'ala kulli shay'in qadeer. Allahumma la mani'a lima a'tayt, wa la mu'tiya lima mana't, wa la yanfa'u dhal-jaddi minkal-jadd.",
      translation: '',
      licensedTranslation:
          'There is no god but Allah, alone, with no partner with Him. To Him belongs the dominion and to Him praise is due, and He is Able to do all things. O Allah, none can withhold what You give and none can give what You withhold, and riches cannot avail a wealthy person against You.',
      hadeethencId: '65102',
      targetCount: 1,
      attribution: 'Sahih al-Bukhari 844, Sahih Muslim 593',
    ),
    DhikrEntry(
      id: 'p3',
      arabicText: 'سُبْحَانَ اللَّهِ.',
      transliteration: 'SubhanAllah',
      translation: '',
      licensedTranslation: 'Glory be to Allah (33 times).',
      hadeethencId: '10948',
      targetCount: 33,
      attribution: 'Sahih Muslim 597',
    ),
    DhikrEntry(
      id: 'p4',
      arabicText: 'الْحَمْدُ لِلَّهِ.',
      transliteration: 'Alhamdulillah',
      translation: '',
      licensedTranslation: 'Praise be to Allah (33 times).',
      hadeethencId: '10948',
      targetCount: 33,
      attribution: 'Sahih Muslim 597',
    ),
    DhikrEntry(
      id: 'p5',
      arabicText: 'اللَّهُ أَكْبَرُ.',
      transliteration: 'Allahu Akbar',
      translation: '',
      licensedTranslation: 'Allah is the Greatest (33 times).',
      hadeethencId: '10948',
      targetCount: 33,
      attribution: 'Sahih Muslim 597',
    ),
    DhikrEntry(
      id: 'p6',
      arabicText:
          'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ.',
      transliteration:
          "La ilaha illallahu wahdahu la shareeka lah, lahul-mulku wa lahul-hamdu wa huwa 'ala kulli shay'in qadeer.",
      translation: '',
      licensedTranslation:
          'There is no god except Allah. He is One and has no partner with Him. To Him belongs sovereignty and to Him belongs praise, and He is Omnipotent over everything.',
      hadeethencId: '10948',
      targetCount: 1,
      attribution: 'Sahih Muslim 597',
    ),
    DhikrEntry(
      id: 'p7',
      arabicText:
          'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ.',
      transliteration: 'Allahu la ilaha illa Huwal-Hayyul-Qayyoom...',
      translation: '',
      licensedTranslation:
          'Whoever recites the Verse of the Kursi right after each obligatory prayer will have nothing preventing him from entering Paradise except that he dies.',
      hadeethencId: '10950',
      targetCount: 1,
      attribution: 'Sunan an-Nasa\'i (al-Kubra 9928), Sahih al-Jami` 6464',
    ),
  ];

  static const List<DhikrEntry> _sleepAdhkar = [
    DhikrEntry(
      id: 's1',
      arabicText:
          'بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي، وَبِكَ أَرْفَعُهُ، فَإِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا، وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا بِمَا تَحْفَظُ بِهِ عِبَادَكَ الصَّالِحِينَ.',
      transliteration:
          "Bismika Rabbi wada'tu janbi, wa bika arfa'uh, fa-in amsakta nafsi farhamha, wa-in arsaltaha fahfazha bima tahfazu bihi 'ibadakas-saliheen.",
      translation: '',
      licensedTranslation:
          'In Your Name, O my Lord, I place my side (on the bed), and by You I will lift it. If You take my soul, then have mercy on it, and if You send it, then protect it as You protect Your righteous slaves.',
      hadeethencId: '6034',
      targetCount: 1,
      attribution: 'Sahih al-Bukhari 6320, Sahih Muslim 2714',
    ),
    DhikrEntry(
      id: 's2',
      arabicText:
          'مَنْ قَرَأَ بِالآيَتَيْنِ مِنْ آخِرِ سُورَةِ البَقَرَةِ فِي لَيْلَةٍ كَفَتَاهُ (آمَنَ الرَّسُولُ بِمَا أُنزِلَ إِلَيْهِ مِن رَّبِّهِ وَالْمُؤْمِنُونَ...).',
      transliteration:
          "Man qara'a bil-ayatayni min akhiri sooratil-Baqarati fee laylatin kafatah (Amanar-Rasoolu bima onzila ilayhi mir-Rabbihi wal-mu'minoon...).",
      translation:
          'Whoever recites the last two verses of Sūrat al-Baqarah at night, they will suffice him.',
      licensedTranslation:
          'Whoever recites the last two verses of Sūrat al-Baqarah at night, they will suffice him.',
      hadeethencId: '6274',
      targetCount: 1,
      attribution: 'Sahih al-Bukhari 5009, Sahih Muslim 808',
    ),
    DhikrEntry(
      id: 's3',
      arabicText: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.',
      transliteration: "Allahumma qini 'adhabaka yawma tab'athu 'ibadak.",
      translation: '',
      licensedTranslation:
          'O Allah, protect me from Your punishment on the Day You gather or resurrect Your servants.',
      hadeethencId: '6167',
      targetCount: 3,
      attribution: 'Sunan Abi Dawood 5045, Jami` at-Tirmidhi 3398',
    ),
    DhikrEntry(
      id: 's4',
      arabicText: 'سُبْحَانَ اللَّهِ (٣٣)، الْحَمْدُ لِلَّهِ (٣٣)، اللَّهُ أَكْبَرُ (٣٤).',
      transliteration: 'SubhanAllah (33x), Alhamdulillah (33x), Allahu Akbar (34x).',
      translation: '',
      licensedTranslation:
          'When you go to bed, say SubhanAllah thirty-three times, Alhamdulillah thirty-three times, and Allahu Akbar thirty-four times. This is better for you than a servant.',
      hadeethencId: '6076',
      targetCount: 100,
      attribution: 'Sahih al-Bukhari 3705, Sahih Muslim 2727',
    ),
  ];

  static const List<DhikrEntry> _wakingAdhkar = [
    DhikrEntry(
      id: 'w1',
      arabicText:
          'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ.',
      transliteration:
          'Allahumma bika asbahna, wa bika amsayna, wa bika nahya, wa bika namoot, wa ilaykan-nushoor.',
      translation:
          'O Allah, by You we have reached the morning, and by You we have reached the evening; by You we live, and by You we die, and to You is the Resurrection.',
      licensedTranslation:
          'O Allah, by You we have reached the morning, and by You we have reached the evening; by You we live, and by You we die, and to You is the Resurrection.',
      hadeethencId: '5490',
      targetCount: 1,
      attribution: 'Sunan Abi Dawood 5068, Jami` at-Tirmidhi 3391',
    ),
    DhikrEntry(
      id: 'w2',
      arabicText:
          'أَفْضَلُ الذِّكْرِ: لَا إِلَٰهَ إِلَّا اللَّهُ، وَأَفْضَلُ الدُّعَاءِ: الْحَمْدُ لِلَّهِ.',
      transliteration:
          "Afdaludh-dhikri La ilaha illallah, wa afdalud-du'a'i Al-hamdulillah.",
      translation:
          'The best dhikr is: "There is no god but Allah" (Lā ilāha illallāh), and the best supplication is: "Praise be to Allah" (Alhamdulillāh).',
      licensedTranslation:
          'The best dhikr is: "There is no god but Allah" (Lā ilāha illallāh), and the best supplication is: "Praise be to Allah" (Alhamdulillāh).',
      hadeethencId: '3567',
      targetCount: 1,
      attribution: 'Jami` at-Tirmidhi 3383, Sunan Ibn Majah 3800',
    ),
    DhikrEntry(
      id: 'w3',
      arabicText:
          'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، اللَّهُ أَكْبَرُ كَبِيرًا، وَالْحَمْدُ لِلَّهِ كَثِيرًا، سُبْحَانَ اللَّهِ رَبِّ الْعَالَمِينَ، لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ الْعَزِيزِ الْحَكِيمِ.',
      transliteration:
          "La ilaha illallahu wahdahu la shareeka lah, Allahu Akbaru kabeera, wal-hamdu lillahi katheera, Subhan-Allahi Rabbil-'alameen, la hawla wa la quwwata illa billahil-'Azeezil-Hakeem.",
      translation:
          'There is no god but Allah, alone with no partner. Allah is the Greatest with all greatness, and abundant praise is due to Allah. Allah, the Lord of the worlds, is exalted above imperfection. There is no might nor power except with Allah, the Mighty and the All-Wise.',
      licensedTranslation:
          'There is no god but Allah, alone with no partner. Allah is the Greatest with all greatness, and abundant praise is due to Allah. Allah, the Lord of the worlds, is exalted above imperfection. There is no might nor power except with Allah, the Mighty and the All-Wise.',
      hadeethencId: '6112',
      targetCount: 1,
      attribution: 'Sahih Muslim 2696',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadPersistedCounts();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(hadeethEncSupplicationsRepositoryProvider).initialize().then((_) {
        if (mounted) setState(() {});
      });
    });
  }


  Future<void> _loadPersistedCounts() async {
    try {
      final repo = ref.read(settingsRepositoryProvider);
      final allEntries = [
        ..._morningAdhkar,
        ..._eveningAdhkar,
        ..._postPrayerAdhkar,
        ..._sleepAdhkar,
        ..._wakingAdhkar,
      ];
      final loaded = <String, int>{};
      for (final entry in allEntries) {
        final val = await repo.getTasbeehCount('adhkar_${entry.id}');
        if (val > 0) {
          loaded[entry.id] = val;
        }
      }
      if (mounted) {
        setState(() {
          _counts.addAll(loaded);
        });
      }
    } catch (_) {}
  }

  void _tapDhikr(DhikrEntry dhikr) {
    final current = _counts[dhikr.id] ?? 0;
    if (current < dhikr.targetCount) {
      final next = current + 1;
      if (next == dhikr.targetCount) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.lightImpact();
      }
      setState(() {
        _counts[dhikr.id] = next;
      });
      try {
        final repo = ref.read(settingsRepositoryProvider);
        repo.setTasbeehCount(
          'adhkar_${dhikr.id}',
          next,
          targetCount: dhikr.targetCount,
        );
      } catch (_) {}
    }
  }

  void _resetDhikr(DhikrEntry dhikr) {
    setState(() {
      _counts[dhikr.id] = 0;
    });
    try {
      final repo = ref.read(settingsRepositoryProvider);
      repo.resetTasbeehCount('adhkar_${dhikr.id}');
    } catch (_) {}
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
                  title: isArabic ? 'التقويم الهجري' : 'Calendar',
                  icon: Icons.calendar_today_outlined,
                  path: '/calendar',
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Header / Licensing Status Card
          AppCard(
            backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 18,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        isArabic
                            ? 'أذكار اليوم والليلة (المتن المعتمد والترجمات الموثقة)'
                            : 'Daily Adhkar & Supplications (Verified Matn & Translations)',
                        style: AppTypography.cardTitle(context).copyWith(
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  isArabic
                      ? '٢٨ ذكراً مأثوراً موثقاً من أمهات كتب السنة (صحيح البخاري، صحيح مسلم، سنن أبي داود، جامع الترمذي، والسنن الكبرى للنسائي). جميع الترجمات والشروح مرخصة رسمياً وموثقة من مركز رواد الترجمة (HadeethEnc.com).'
                      : '28 authentic remembrances verified against primary Sunnah collections (Sahih al-Bukhari, Sahih Muslim, Sunan Abi Dawood, Jami` at-Tirmidhi, and Sunan an-Nasa\'i). All translations and commentaries are officially licensed and verified from Rowwad Translation Center (HadeethEnc.com).',
                  style: AppTypography.caption(context).copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Categories Horizontal Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildCategoryChip(
                  label: isArabic ? 'جميع الأذكار' : 'All Adhkar',
                  icon: Icons.auto_awesome_mosaic_outlined,
                  category: AdhkarCategory.all,
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _buildCategoryChip(
                  label: isArabic ? 'أذكار الصباح' : 'Morning',
                  icon: Icons.wb_sunny_outlined,
                  category: AdhkarCategory.morning,
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _buildCategoryChip(
                  label: isArabic ? 'أذكار المساء' : 'Evening',
                  icon: Icons.nightlight_round,
                  category: AdhkarCategory.evening,
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _buildCategoryChip(
                  label: isArabic ? 'بعد الصلاة' : 'After Prayer',
                  icon: Icons.access_time,
                  category: AdhkarCategory.postPrayer,
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _buildCategoryChip(
                  label: isArabic ? 'أذكار النوم' : 'Before Sleep',
                  icon: Icons.bedtime_outlined,
                  category: AdhkarCategory.sleep,
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _buildCategoryChip(
                  label: isArabic ? 'الاستيقاظ' : 'Waking Up',
                  icon: Icons.wb_twilight,
                  category: AdhkarCategory.waking,
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _buildCategoryChip(
                  label: isArabic ? 'أدعية موثقة (HadeethEnc)' : 'Verified (HadeethEnc)',
                  icon: Icons.verified_outlined,
                  category: AdhkarCategory.hadeethenc,
                  isDark: isDark,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // 1. Morning Adhkar Section
          if (_selectedCategory == AdhkarCategory.all || _selectedCategory == AdhkarCategory.morning) ...[
            _buildSectionHeader(
              context,
              isArabic ? 'أذكار الصباح' : 'Morning Adhkar',
              Icons.wb_sunny_outlined,
              _morningAdhkar,
              isDark,
              isArabic,
            ),
            const SizedBox(height: AppSpacing.xs),
            ..._morningAdhkar.map((d) => _buildDhikrCard(d, context, isDark, isArabic)),
            const SizedBox(height: AppSpacing.lg),
          ],

          // 2. Post-Prayer Adhkar Section
          if (_selectedCategory == AdhkarCategory.all || _selectedCategory == AdhkarCategory.postPrayer) ...[
            _buildSectionHeader(
              context,
              isArabic ? 'أذكار بعد الصلاة' : 'After Prayer Adhkar',
              Icons.access_time,
              _postPrayerAdhkar,
              isDark,
              isArabic,
            ),
            const SizedBox(height: AppSpacing.xs),
            ..._postPrayerAdhkar.map((d) => _buildDhikrCard(d, context, isDark, isArabic)),
            const SizedBox(height: AppSpacing.lg),
          ],

          // 3. Evening Adhkar Section
          if (_selectedCategory == AdhkarCategory.all || _selectedCategory == AdhkarCategory.evening) ...[
            _buildSectionHeader(
              context,
              isArabic ? 'أذكار المساء' : 'Evening Adhkar',
              Icons.nightlight_round,
              _eveningAdhkar,
              isDark,
              isArabic,
            ),
            const SizedBox(height: AppSpacing.xs),
            ..._eveningAdhkar.map((d) => _buildDhikrCard(d, context, isDark, isArabic)),
            const SizedBox(height: AppSpacing.lg),
          ],

          // 4. Sleep Adhkar Section
          if (_selectedCategory == AdhkarCategory.all || _selectedCategory == AdhkarCategory.sleep) ...[
            _buildSectionHeader(
              context,
              isArabic ? 'أذكار النوم' : 'Before Sleep Adhkar',
              Icons.bedtime_outlined,
              _sleepAdhkar,
              isDark,
              isArabic,
            ),
            const SizedBox(height: AppSpacing.xs),
            ..._sleepAdhkar.map((d) => _buildDhikrCard(d, context, isDark, isArabic)),
            const SizedBox(height: AppSpacing.lg),
          ],

          // 5. Waking Adhkar Section
          if (_selectedCategory == AdhkarCategory.all || _selectedCategory == AdhkarCategory.waking) ...[
            _buildSectionHeader(
              context,
              isArabic ? 'أذكار الاستيقاظ' : 'Upon Waking Adhkar',
              Icons.wb_twilight,
              _wakingAdhkar,
              isDark,
              isArabic,
            ),
            const SizedBox(height: AppSpacing.xs),
            ..._wakingAdhkar.map((d) => _buildDhikrCard(d, context, isDark, isArabic)),
            const SizedBox(height: AppSpacing.lg),
          ],

          // 6. HadeethEnc Verified Prophetic Supplications Section
          if (_selectedCategory == AdhkarCategory.all || _selectedCategory == AdhkarCategory.hadeethenc) ...[
            _buildHadeethEncSupplicationsSection(context, isDark, isArabic),
            const SizedBox(height: AppSpacing.lg),
          ],

          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
    List<DhikrEntry> entries,
    bool isDark,
    bool isArabic,
  ) {
    return AppSectionHeader(
      title: title,
      icon: icon,
      actionLabel: isArabic ? 'إعادة ضبط' : 'Reset All',
      onAction: () {
        for (final d in entries) {
          _resetDhikr(d);
        }
      },
    );
  }

  Widget _buildCategoryChip({
    required String label,
    required IconData icon,
    required AdhkarCategory category,
    required bool isDark,
  }) {
    final isSelected = _selectedCategory == category;
    final accentColor = isDark ? AppColors.gold : AppColors.tealPrimary;
    return ChoiceChip(
      avatar: Icon(
        icon,
        size: 16,
        color: isSelected
            ? (isDark ? Colors.black : Colors.white)
            : accentColor,
      ),
      label: Text(label),
      selected: isSelected,
      selectedColor: accentColor,
      backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        side: BorderSide(
          color: isSelected ? accentColor : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
        ),
      ),
      labelStyle: TextStyle(
        color: isSelected
            ? (isDark ? Colors.black : Colors.white)
            : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        fontSize: 12,
      ),
      onSelected: (val) {
        setState(() {
          _selectedCategory = val ? category : AdhkarCategory.all;
        });
      },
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

  Widget _buildDhikrCard(DhikrEntry dhikr, BuildContext context, bool isDark, bool isArabic) {
    final currentCount = _counts[dhikr.id] ?? 0;
    final isCompleted = currentCount >= dhikr.targetCount;
    final suppRepo = ref.read(hadeethEncSupplicationsRepositoryProvider);
    final matchedEntry = dhikr.hadeethencId != null ? suppRepo.getById(dhikr.hadeethencId!) : null;
    final primaryColor = isDark ? AppColors.gold : AppColors.tealPrimary;

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: AppCard(
        padding: AppSpacing.cardPadding,
        onTap: isCompleted ? null : () => _tapDhikr(dhikr),
        borderColor: isCompleted ? (isDark ? AppColors.gold : AppColors.tealPrimary) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              dhikr.arabicText,
              style: AppTypography.hadithArabic(context, fontSize: 17),
              textDirection: TextDirection.rtl,
            ),
            if (dhikr.licensedTranslation != null && dhikr.licensedTranslation!.isNotEmpty) ...[
              if (!isArabic) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  dhikr.licensedTranslation!,
                  style: AppTypography.bodySmall(context).copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    key: ValueKey('dhikr_hadeethenc_badge_${dhikr.id}'),
                    onTap: matchedEntry != null ? () => HadeethEncDetailSheet.show(context, matchedEntry) : null,
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: primaryColor.withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified_outlined, size: 12, color: primaryColor),
                          const SizedBox(width: 4),
                          Text(
                            'Rowwad / HadeethEnc (v1.0.0) • View Full Commentary',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ] else if (dhikr.translation.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                dhikr.translation,
                style: AppTypography.bodySmall(context).copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          dhikr.attribution,
                          style: AppTypography.caption(context).copyWith(
                            color: isDark ? AppColors.gold : AppColors.goldMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (matchedEntry != null && isArabic) ...[
                        const SizedBox(width: 6),
                        AccessibleTapTarget(
                          semanticLabel: 'عرض الشرح والفوائد والتخريج',
                          onTap: () => HadeethEncDetailSheet.show(context, matchedEntry),
                          child: Container(
                            key: ValueKey('dhikr_commentary_btn_${dhikr.id}'),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: primaryColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.menu_book_outlined, size: 12, color: primaryColor),
                                const SizedBox(width: 3),
                                Text(
                                  'الشرح والتخريج',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Row(
                  children: [
                    if (currentCount > 0)
                      AccessibleTapTarget(
                        semanticLabel: isArabic ? 'إعادة ضبط العداد' : 'Reset count',
                        onTap: () => _resetDhikr(dhikr),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(Icons.refresh, size: 16),
                        ),
                      ),
                    AccessibleTapTarget(
                      semanticLabel: isArabic
                          ? 'تسجيل الذكر ($currentCount/${dhikr.targetCount})'
                          : 'Count dhikr ($currentCount/${dhikr.targetCount})',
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
    ),
    );
  }

  Widget _buildHadeethEncSupplicationsSection(
    BuildContext context,
    bool isDark,
    bool isArabic,
  ) {
    final repo = ref.watch(hadeethEncSupplicationsRepositoryProvider);
    final entries = repo.getAllEntries();
    final primaryColor = isDark ? AppColors.gold : AppColors.tealPrimary;
    final secondaryTextColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.verified_outlined,
                  size: 20,
                  color: primaryColor,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  isArabic ? 'أدعية نبوية موثقة (HadeethEnc)' : 'Verified Supplications (HadeethEnc)',
                  style: AppTypography.cardTitle(context).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
              child: Text(
                '${entries.length} ${isArabic ? "أذكار" : "items"}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),

        // Collection Attribution & Compliance Banner Card
        AppCard(
          backgroundColor: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.08),
          borderColor: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.25),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.shield_outlined, size: 16, color: primaryColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      isArabic
                          ? 'مجموعة مستقلة موثقة • مركز رواد الترجمة (v1.0.0)'
                          : 'Independent Verified Collection • Rowwad Translation Center (v1.0.0)',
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
                    ? 'أدعية وأذكار نبوية مستخرجة من موسوعة الأحاديث النبوية (HadeethEnc.com) مع الترجمة الإنجليزية والشرح والفوائد والتخريج كاملة. تم نشرها كمجموعة منفصلة حفاظاً على دقة العزو التام وعدم خلطها بأذكار حصن المسلم، مع إتاحة الشرح الكامل عبر كل بطاقة التزاماً بالشرط الرابع للترخيص. الملاحظات: info@hadeethenc.com.'
                    : 'Authentic prophetic supplications curated from HadeethEnc.com with verified English translations, scholarly commentary, benefits, and takhrij. Presented as an independent collection strictly preserving full scholarly transcripts and attribution without altering NOOR\'s core Hisn al-Muslim items. Notes/corrections: info@hadeethenc.com.',
                style: AppTypography.caption(context).copyWith(
                  color: secondaryTextColor,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Entries
        if (entries.isEmpty)
          const SizedBox(height: AppSpacing.md)
        else
          ...entries.map((entry) => _buildHadeethEncSupplicationCard(entry, context, isDark, isArabic)),
      ],
    );
  }

  Widget _buildHadeethEncSupplicationCard(
    HadeethEncEntry entry,
    BuildContext context,
    bool isDark,
    bool isArabic,
  ) {
    final primaryColor = isDark ? AppColors.gold : AppColors.tealPrimary;
    final surfaceSubtle = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryTextColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Row: Item Number, Title, Match Tag
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '#${entry.nawawiNumber}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    entry.title,
                    style: AppTypography.cardTitle(context).copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (entry.matchClassification == 'EXACT_MATCH')
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.teal.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.teal.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      isArabic ? 'مطابق لأذكار نور' : 'Exact Match',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                  )
                else if (entry.matchClassification == 'SEPARATE_ITEM')
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      isArabic ? 'دعاء مستقل' : 'Standalone',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ),
              ],
            ),
            if (entry.matchedNoorId.isNotEmpty && entry.matchClassification == 'EXACT_MATCH') ...[
              const SizedBox(height: 2),
              Text(
                isArabic ? 'المرجع المقابل في نور: ${entry.matchedNoorId}' : 'NOOR Match: ${entry.matchedNoorId}',
                style: TextStyle(
                  fontSize: 10,
                  color: secondaryTextColor,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),

            // Arabic Matn
            Text(
              entry.hadeethAr,
              style: AppTypography.hadithArabic(context, fontSize: 16),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppSpacing.xs),

            // Authorized English Translation
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: surfaceSubtle,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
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
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      if (entry.grade.isNotEmpty)
                        Text(
                          entry.grade,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.hadeeth,
                    style: AppTypography.bodySmall(context).copyWith(
                      color: textColor,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),

            // Attribution and Source Info
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${entry.attribution} • HadeethEnc ID: ${entry.id}',
                    style: AppTypography.caption(context).copyWith(
                      color: isDark ? AppColors.gold : AppColors.goldMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),

            // Action Button: View Full Commentary / Transcript
            OutlinedButton.icon(
              key: ValueKey('hadeethenc_detail_${entry.id}'),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryColor,
                side: BorderSide(color: primaryColor.withValues(alpha: 0.5)),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
              ),
              icon: const Icon(Icons.menu_book_outlined, size: 16),
              label: Text(
                isArabic ? 'عرض الشرح والفوائد والتخريج كاملاً' : 'View Full Transcript & Commentary',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                HadeethEncDetailSheet.show(context, entry);
              },
            ),
          ],
        ),
      ),
    );
  }
}
