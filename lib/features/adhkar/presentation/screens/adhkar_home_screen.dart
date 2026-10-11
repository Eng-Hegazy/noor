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

enum AdhkarCategory {
  all,
  morning,
  evening,
  postPrayer,
  sleep,
  waking,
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
          'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ. رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ.',
      transliteration:
          "Asbahna wa-asbahal-mulku lillah, wal-hamdu lillah, la ilaha illallahu wahdahu la shareeka lah, lahul-mulku wa lahul-hamdu wa huwa 'ala kulli shay'in qadeer. Rabbi as'aluka khayra ma fi hadhal-yawmi wa khayra ma ba'dahu, wa a'udhu bika min sharri ma fi hadhal-yawmi wa sharri ma ba'dahu, Rabbi a'udhu bika minal-kasali wa soo'il-kibar, Rabbi a'udhu bika min 'adhabin fin-nari wa 'adhabin fil-qabr.",
      translation:
          'We have entered the morning and the kingdom belongs to Allah, praise be to Allah. None has the right to be worshipped except Allah alone, without partner. To Him belongs all sovereignty and praise, and He has power over all things. My Lord, I ask You for the good of this day and what comes after it, and I seek refuge in You from the evil of this day and what comes after it. My Lord, I seek refuge in You from laziness and the hardships of old age. My Lord, I seek refuge in You from punishment in the Fire and punishment in the grave.',
      targetCount: 1,
      attribution: 'Sahih Muslim 2723',
    ),
    DhikrEntry(
      id: 'm2',
      arabicText:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ لَكَ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
      transliteration:
          "Allahumma Anta Rabbi la ilaha illa Ant, khalaqtani wa ana 'abduk, wa ana 'ala 'ahdika wa wa'dika mastata't, a'udhu bika min sharri ma sana't, aboo'u laka bini'matika 'alayya, wa aboo'u laka bidhanbi faghfir li fa-innahu la yaghfirudh-dhunooba illa Ant.",
      translation:
          'O Allah, You are my Lord, there is no god worthy of worship except You. You created me and I am Your servant, and I remain upon Your covenant and promise as much as I am able. I seek refuge in You from the evil of what I have done. I acknowledge before You Your blessing upon me, and I acknowledge my sin, so forgive me, for none forgives sins except You.',
      targetCount: 1,
      attribution: 'Sahih al-Bukhari 6306 (Sayyid al-Istighfar)',
    ),
    DhikrEntry(
      id: 'm3',
      arabicText: 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ.',
      transliteration:
          'Allahumma bika asbahna, wa bika amsayna, wa bika nahya, wa bika namoot, wa ilaykan-nushoor.',
      translation:
          'O Allah, by You we enter the morning and by You we enter the evening, by You we live and by You we die, and to You is the final return.',
      targetCount: 1,
      attribution: 'Jami` at-Tirmidhi 3391, Sunan Abi Dawood 5068',
    ),
    DhikrEntry(
      id: 'm4',
      arabicText:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ، وَهُوَ السَّمِيعُ الْعَلِيمُ.',
      transliteration:
          "Bismillahil-ladhi la yadurru ma'as-mihi shay'un fil-ardi wa la fis-sama'i wa Huwas-Sami'ul-'Aleem.",
      translation:
          'In the Name of Allah, with Whose Name nothing can cause harm in the earth nor in the heavens, and He is the All-Hearing, the All-Knowing.',
      targetCount: 3,
      attribution: 'Sunan Abi Dawood 5088, Jami` at-Tirmidhi 3388',
    ),
    DhikrEntry(
      id: 'm5',
      arabicText: 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا.',
      transliteration:
          "Radeetu billahi Rabba, wa bil-Islami deena, wa bi-Muhammadin sallallahu 'alayhi wa sallama Nabiyya.",
      translation:
          'I am pleased with Allah as my Lord, with Islam as my religion, and with Muhammad (peace be upon him) as my Prophet.',
      targetCount: 3,
      attribution: 'Sunan Abi Dawood 5072, Jami` at-Tirmidhi 3389',
    ),
    DhikrEntry(
      id: 'm6',
      arabicText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ: عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ.',
      transliteration:
          "Subhan-Allahi wa bihamdihi: 'adada khalqihi, wa rida nafsihi, wa zinata 'arshihi, wa midada kalimatih.",
      translation:
          'Glory is to Allah and praise is to Him: by the number of His creation, by His pleasure, by the weight of His Throne, and the ink of His words.',
      targetCount: 3,
      attribution: 'Sahih Muslim 2726',
    ),
    DhikrEntry(
      id: 'm7',
      arabicText: 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ.',
      transliteration:
          "Ya Hayyu Ya Qayyoomu bi-rahmatika astagheeth, aslih li sha'ni kullahu, wa la takilni ila nafsi tarfata 'ayn.",
      translation:
          'O Ever-Living, O Self-Sustaining, by Your mercy I seek assistance. Rectify for me all of my affairs, and do not leave me to myself even for the blink of an eye.',
      targetCount: 1,
      attribution: 'Sunan an-Nasa\'i (al-Kubra 10405), Al-Mustadrak 1/545',
    ),
    DhikrEntry(
      id: 'm8',
      arabicText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.',
      transliteration: 'Subhan-Allahi wa bihamdihi.',
      translation: 'Glory be to Allah and His is the praise (100 times).',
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
      translation:
          'We have entered the evening and the kingdom belongs to Allah, praise be to Allah. None has the right to be worshipped except Allah alone, without partner. To Him belongs all sovereignty and praise...',
      targetCount: 1,
      attribution: 'Sahih Muslim 2723',
    ),
    DhikrEntry(
      id: 'e2',
      arabicText:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ لَكَ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
      transliteration:
          "Allahumma Anta Rabbi la ilaha illa Ant, khalaqtani wa ana 'abduk, wa ana 'ala 'ahdika wa wa'dika mastata't...",
      translation:
          'O Allah, You are my Lord, there is no god worthy of worship except You. You created me and I am Your servant...',
      targetCount: 1,
      attribution: 'Sahih al-Bukhari 6306 (Sayyid al-Istighfar)',
    ),
    DhikrEntry(
      id: 'e3',
      arabicText: 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ.',
      transliteration:
          'Allahumma bika amsayna, wa bika asbahna, wa bika nahya, wa bika namoot, wa ilaykal-maseer.',
      translation:
          'O Allah, by You we enter the evening and by You we enter the morning, by You we live and by You we die, and to You is the final return.',
      targetCount: 1,
      attribution: 'Jami` at-Tirmidhi 3391',
    ),
    DhikrEntry(
      id: 'e4',
      arabicText: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.',
      transliteration: "A'udhu bi-kalimatil-lahit-tammati min sharri ma khalaq.",
      translation: 'I seek refuge in the perfect words of Allah from the evil of what He has created.',
      targetCount: 3,
      attribution: 'Sahih Muslim 2709',
    ),
    DhikrEntry(
      id: 'e5',
      arabicText:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ، وَهُوَ السَّمِيعُ الْعَلِيمُ.',
      transliteration:
          "Bismillahil-ladhi la yadurru ma'as-mihi shay'un fil-ardi wa la fis-sama'i wa Huwas-Sami'ul-'Aleem.",
      translation:
          'In the Name of Allah, with Whose Name nothing can cause harm in the earth nor in the heavens, and He is the All-Hearing, the All-Knowing.',
      targetCount: 3,
      attribution: 'Sunan Abi Dawood 5088, Jami` at-Tirmidhi 3388',
    ),
    DhikrEntry(
      id: 'e6',
      arabicText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.',
      transliteration: 'Subhan-Allahi wa bihamdihi.',
      translation: 'Glory be to Allah and His is the praise (100 times).',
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
      translation:
          'I ask Allah for forgiveness (three times). O Allah, You are Peace and from You comes peace. Blessed are You, O Owner of majesty and honor.',
      targetCount: 1,
      attribution: 'Sahih Muslim 591',
    ),
    DhikrEntry(
      id: 'p2',
      arabicText:
          'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ، اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ، وَلَا مُعْطِيَ لِمَا مَنَعْتَ، وَلَا يَنْفَعُ ذَا الْجَدِّ مِنْكَ الْجَدُّ.',
      transliteration:
          "La ilaha illallahu wahdahu la shareeka lah, lahul-mulku wa lahul-hamdu wa huwa 'ala kulli shay'in qadeer. Allahumma la mani'a lima a'tayt, wa la mu'tiya lima mana't, wa la yanfa'u dhal-jaddi minkal-jadd.",
      translation:
          'None has the right to be worshipped except Allah alone, without partner. O Allah, none can prevent what You have given, and none can give what You have withheld.',
      targetCount: 1,
      attribution: 'Sahih al-Bukhari 844, Sahih Muslim 593',
    ),
    DhikrEntry(
      id: 'p3',
      arabicText: 'سُبْحَانَ اللَّهِ.',
      transliteration: 'SubhanAllah',
      translation: 'Glory be to Allah (33 times).',
      targetCount: 33,
      attribution: 'Sahih Muslim 597',
    ),
    DhikrEntry(
      id: 'p4',
      arabicText: 'الْحَمْدُ لِلَّهِ.',
      transliteration: 'Alhamdulillah',
      translation: 'Praise be to Allah (33 times).',
      targetCount: 33,
      attribution: 'Sahih Muslim 597',
    ),
    DhikrEntry(
      id: 'p5',
      arabicText: 'اللَّهُ أَكْبَرُ.',
      transliteration: 'Allahu Akbar',
      translation: 'Allah is the Greatest (33 times).',
      targetCount: 33,
      attribution: 'Sahih Muslim 597',
    ),
    DhikrEntry(
      id: 'p6',
      arabicText:
          'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ.',
      transliteration:
          "La ilaha illallahu wahdahu la shareeka lah, lahul-mulku wa lahul-hamdu wa huwa 'ala kulli shay'in qadeer.",
      translation: 'None has the right to be worshipped except Allah alone, without partner (completing 100).',
      targetCount: 1,
      attribution: 'Sahih Muslim 597',
    ),
    DhikrEntry(
      id: 'p7',
      arabicText:
          'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ.',
      transliteration: 'Allahu la ilaha illa Huwal-Hayyul-Qayyoom...',
      translation: 'Ayat al-Kursi recited after every obligatory prayer.',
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
      translation:
          'In Your Name, my Lord, I lay down my side and by You I raise it up. If You keep my soul, then have mercy upon it, and if You release it, then protect it with that wherewith You protect Your righteous slaves.',
      targetCount: 1,
      attribution: 'Sahih al-Bukhari 6320, Sahih Muslim 2714',
    ),
    DhikrEntry(
      id: 's2',
      arabicText: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.',
      transliteration: 'Bismikallahumma amootu wa ahya.',
      translation: 'In Your Name, O Allah, I die and I live.',
      targetCount: 1,
      attribution: 'Sahih al-Bukhari 6314',
    ),
    DhikrEntry(
      id: 's3',
      arabicText: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.',
      transliteration: "Allahumma qini 'adhabaka yawma tab'athu 'ibadak.",
      translation: 'O Allah, save me from Your punishment on the Day You resurrect Your slaves.',
      targetCount: 3,
      attribution: 'Sunan Abi Dawood 5045, Jami` at-Tirmidhi 3398',
    ),
    DhikrEntry(
      id: 's4',
      arabicText: 'سُبْحَانَ اللَّهِ (٣٣)، الْحَمْدُ لِلَّهِ (٣٣)، اللَّهُ أَكْبَرُ (٣٤).',
      transliteration: 'SubhanAllah (33x), Alhamdulillah (33x), Allahu Akbar (34x).',
      translation: 'Glorification and praise of Allah before sleep.',
      targetCount: 100,
      attribution: 'Sahih al-Bukhari 3705, Sahih Muslim 2727',
    ),
  ];

  static const List<DhikrEntry> _wakingAdhkar = [
    DhikrEntry(
      id: 'w1',
      arabicText: 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ.',
      transliteration: "Alhamdu lillahil-ladhi ahyana ba'da ma amatana wa ilayhin-nushoor.",
      translation: 'Praise is to Allah Who gave us life after He caused us to die, and to Him is the resurrection.',
      targetCount: 1,
      attribution: 'Sahih al-Bukhari 6312, Sahih Muslim 2711',
    ),
    DhikrEntry(
      id: 'w2',
      arabicText: 'الْحَمْدُ لِلَّهِ الَّذِي عَافَانِي فِي جَسَدِي، وَرَدَّ عَلَيَّ رُوحِي، وَأَذِنَ لِي بِذِكْرِهِ.',
      transliteration: "Alhamdu lillahil-ladhi 'afani fi jasadi, wa radda 'alayya roohee, wa adhina li bi-dhikrih.",
      translation: 'Praise is to Allah Who gave vitality to my body, returned to me my soul, and permitted me to remember Him.',
      targetCount: 1,
      attribution: 'Jami` at-Tirmidhi 3401',
    ),
    DhikrEntry(
      id: 'w3',
      arabicText:
          'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ. سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَٰهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ الْعَلِيِّ الْعَظِيمِ، رَبِّ اغْفِرْ لِي.',
      transliteration:
          'La ilaha illallahu wahdahu la shareeka lah... SubhanAllahi wal-hamdu lillahi wa la ilaha illallahu wallahu akbar...',
      translation:
          'Whoever wakes up at night and says this and supplicates, he will be answered; and if he prays, his prayer will be accepted.',
      targetCount: 1,
      attribution: 'Sahih al-Bukhari 1154',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadPersistedCounts();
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isDark ? AppColors.gold : AppColors.tealPrimary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              title,
              style: AppTypography.cardTitle(context).copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        AccessibleTapTarget(
          semanticLabel: isArabic ? 'إعادة ضبط القسم' : 'Reset Section',
          onTap: () {
            for (final d in entries) {
              _resetDhikr(d);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                Icon(
                  Icons.refresh,
                  size: 16,
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                ),
                const SizedBox(width: 4),
                Text(
                  isArabic ? 'إعادة ضبط' : 'Reset All',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChip({
    required String label,
    required IconData icon,
    required AdhkarCategory category,
    required bool isDark,
  }) {
    final isSelected = _selectedCategory == category;
    return ChoiceChip(
      avatar: Icon(
        icon,
        size: 16,
        color: isSelected
            ? Colors.white
            : (isDark ? AppColors.gold : AppColors.tealPrimary),
      ),
      label: Text(label),
      selected: isSelected,
      selectedColor: isDark ? AppColors.gold : AppColors.tealPrimary,
      labelStyle: TextStyle(
        color: isSelected
            ? Colors.white
            : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 13,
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
              style: AppTypography.bodySmall(context).copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    dhikr.attribution,
                    style: AppTypography.caption(context).copyWith(
                      color: isDark ? AppColors.gold : AppColors.goldMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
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
    );
  }
}
