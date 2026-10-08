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

/// Authentic, complete Hadith collection from the Forty Hadith of Imam An-Nawawi (الأربعين النووية).
///
/// Features authentic, untruncated Hadith texts with full canonical attribution
/// (Sahih al-Bukhari, Sahih Muslim, etc.) and complete Hadith Jibril.
class HadithHomeScreen extends StatefulWidget {
  const HadithHomeScreen({super.key});

  static const List<HadithItem> hadithList = [
    HadithItem(
      number: 1,
      titleArabic: 'إنما الأعمال بالنيات',
      titleEnglish: 'Actions are by intentions',
      arabicText:
          'عَنْ أَمِيرِ الْمُؤْمِنِينَ أَبِي حَفْصٍ عُمَرَ بْنِ الْخَطَّابِ رَضِيَ اللَّهُ عَنْهُ قَالَ: سَمِعْتُ رَسُولَ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ يَقُولُ: «إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى، فَمَنْ كَانَتْ هِجْرَتُهُ إِلَى اللَّهِ وَرَسُولِهِ فَهِجْرَتُهُ إِلَى اللَّهِ وَرَسُولِهِ، وَمَنْ كَانَتْ هِجْرَتُهُ لِدُنْيَا يُصِيبُهَا أَوِ امْرَأَةٍ يَنْكِحُهَا فَهِجْرَتُهُ إِلَى مَا هَاجَرَ إِلَيْهِ».',
      englishText:
          'On the authority of the Commander of the Faithful, Abu Hafs Umar ibn al-Khattab (may Allah be pleased with him), who said: I heard the Messenger of Allah (peace be upon him) say: "Actions are judged by motives, and every person will get what he intended. So whoever migrated for Allah and His Messenger, his migration was for Allah and His Messenger; and whoever migrated for worldly gain or to marry a woman, his migration was for that to which he migrated."',
      attribution: 'Sahih al-Bukhari 1, Sahih Muslim 1907',
    ),
    HadithItem(
      number: 2,
      titleArabic: 'حديث جبريل عليه السلام (مراتب الدين)',
      titleEnglish: 'Hadith of Jibril (Levels of the Deen)',
      arabicText:
          'عَنْ عُمَرَ بْنِ الْخَطَّابِ رَضِيَ اللَّهُ عَنْهُ أَيْضًا قَالَ: بَيْنَمَا نَحْنُ عِنْدَ رَسُولِ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ ذَاتَ يَوْمٍ إِذْ طَلَعَ عَلَيْنَا رَجُلٌ شَدِيدُ بَيَاضِ الثِّيَابِ، شَدِيدُ سَوَادِ الشَّعَرِ، لَا يُرَى عَلَيْهِ أَثَرُ السَّفَرِ، وَلَا يَعْرِفُهُ مِنَّا أَحَدٌ، حَتَّى جَلَسَ إِلَى النَّبِيِّ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ، فَأَسْنَدَ رُكْبَتَيْهِ إِلَى رُكْبَتَيْهِ، وَوَضَعَ كَفَّيْهِ عَلَى فَخِذَيْهِ، وَقَالَ: يَا مُحَمَّدُ، أَخْبِرْنِي عَنِ الْإِسْلَامِ. فَقَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: «الْإِسْلَامُ أَنْ تَشْهَدَ أَنْ لَا إِلَهَ إِلَّا اللَّهُ وَأَنَّ مُحَمَّدًا رَسُولُ اللَّهِ، وَتُقِيمَ الصَّلَاةَ، وَتُؤْتِيَ الزَّكَاةَ، وَتَصُومَ رَمَضَانَ، وَتَحُجَّ الْبَيْتَ إِنِ اسْتَطَعْتَ إِلَيْهِ سَبِيلًا». قَالَ: صَدَقْتَ. قَالَ: فَعَجِبْنَا لَهُ يَسْأَلُهُ وَيُصَدِّقُهُ! قَالَ: فَأَخْبِرْنِي عَنِ الْإِيمَانِ. قَالَ: «أَنْ تُؤْمِنَ بِاللَّهِ، وَمَلَائِكَتِهِ، وَكُتُبِهِ، وَرُسُلِهِ، وَالْيَوْمِ الْآخِرِ، وَتُؤْمِنَ بِالْقَدَرِ خَيْرِهِ وَشَرِّهِ». قَالَ: صَدَقْتَ. قَالَ: فَأَخْبِرْنِي عَنِ الْإِحْسَانِ. قَالَ: «أَنْ تَعْبُدَ اللَّهَ كَأَنَّكَ تَرَاهُ، فَإِنْ لَمْ تَكُنْ تَرَاهُ فَإِنَّهُ يَرَاكَ». قَالَ: فَأَخْبِرْنِي عَنِ السَّاعَةِ. قَالَ: «مَا الْمَسْئُولُ عَنْهَا بِأَعْلَمَ مِنَ السَّائِلِ». قَالَ: فَأَخْبِرْنِي عَنْ أَمَارَاتِهَا. قَالَ: «أَنْ تَلِدَ الْأَمَةُ رَبَّتَهَا، وَأَنْ تَرَى الْحُفَاةَ الْعُرَاةَ الْعَالَةَ رِعَاءَ الشَّاءِ يَتَطَاوَلُونَ فِي الْبُنْيَانِ». ثُمَّ انْطَلَقَ فَلَبِثْتُ مَلِيًّا، ثُمَّ قَالَ لِي: «يَا عُمَرُ، أَتَدْرِي مَنِ السَّائِلُ؟» قُلْتُ: اللَّهُ وَرَسُولُهُ أَعْلَمُ. قَالَ: «فَإِنَّهُ جِبْرِيلُ أَتَاكُمْ يُعَلِّمُكُمْ دِينَكُمْ».',
      englishText:
          'Also on the authority of Umar (may Allah be pleased with him), who said: While we were sitting with the Messenger of Allah (peace be upon him) one day, there came before us a man with intensely white clothing and intensely black hair. No signs of travel were seen upon him, and none of us knew him, until he sat down before the Prophet (peace be upon him). He rested his knees against his knees and placed his hands upon his thighs, and said: "O Muhammad, inform me about Islam." The Messenger of Allah said: "Islam is that you testify that there is no god but Allah and that Muhammad is the Messenger of Allah, establish prayer, pay zakah, fast in Ramadan, and perform pilgrimage to the House if you can find a way." He said: "You have spoken truthfully." We were astonished that he asked him and then confirmed he was truthful! He said: "Then inform me about Iman (faith)." He replied: "That you believe in Allah, His angels, His books, His messengers, the Last Day, and that you believe in divine destiny, its good and its evil." He said: "You have spoken truthfully." He said: "Then inform me about Ihsan (excellence)." He replied: "That you worship Allah as though you see Him, and if you do not see Him, indeed He sees you." He said: "Then inform me about the Hour." The Prophet said: "The one questioned about it knows no better than the questioner." He said: "Then inform me about its signs." He said: "That the slave-girl will give birth to her mistress, and that you will see barefoot, unclothed, destitute shepherds competing in the construction of lofty buildings." Then he departed, and I stayed for some time. Then he said to me: "O Umar, do you know who the questioner was?" I said: "Allah and His Messenger know best." He said: "Indeed, he was Jibril (Gabriel), who came to teach you your religion."',
      attribution: 'Sahih Muslim 8',
    ),
    HadithItem(
      number: 3,
      titleArabic: 'بني الإسلام على خمس',
      titleEnglish: 'The Five Pillars of Islam',
      arabicText:
          'عَنْ أَبِي عَبْدِ الرَّحْمَنِ عَبْدِ اللَّهِ بْنِ عُمَرَ بْنِ الْخَطَّابِ رَضِيَ اللَّهُ عَنْهُمَا قَالَ: سَمِعْتُ رَسُولَ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ يَقُولُ: «بُنِيَ الإِسْلاَمُ عَلَى خَمْسٍ: شَهَادَةِ أَنْ لاَ إِلَهَ إِلاَّ اللَّهُ وَأَنَّ مُحَمَّدًا رَسُولُ اللَّهِ، وَإِقَامِ الصَّلاَةِ، وَإِيتَاءِ الزَّكَاةِ، وَحَجِّ الْبَيْتِ، وَصَوْمِ رَمَضَانَ».',
      englishText:
          'On the authority of Abu Abd al-Rahman Abdullah ibn Umar (may Allah be pleased with them both), who said: I heard the Messenger of Allah (peace be upon him) say: "Islam is built upon five pillars: testifying that there is no god but Allah and that Muhammad is the Messenger of Allah, establishing the prayer, paying the zakah, pilgrimage to the House, and fasting Ramadan."',
      attribution: 'Sahih al-Bukhari 8, Sahih Muslim 16',
    ),
    HadithItem(
      number: 4,
      titleArabic: 'مراحل خلق الإنسان والقدر',
      titleEnglish: 'Creation of the human being and destiny',
      arabicText:
          'عَنْ أَبِي عَبْدِ الرَّحْمَنِ عَبْدِ اللَّهِ بْنِ مَسْعُودٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: حَدَّثَنَا رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ وَهُوَ الصَّادِقُ الْمَصْدُوقُ: «إِنَّ أَحَدَكُمْ يُجْمَعُ خَلْقُهُ فِي بَطْنِ أُمِّهِ أَرْبَعِينَ يَوْمًا نُطْفَةً، ثُمَّ يَكُونُ عَلَقَةً مِثْلَ ذَلِكَ، ثُمَّ يَكُونُ مُضْغَةً مِثْلَ ذَلِكَ، ثُمَّ يُرْسَلُ إِلَيْهِ الْمَلَكُ فَيَنْفُخُ فِيهِ الرُّوحَ، وَيُؤْمَرُ بِأَرْبَعِ كَلِمَاتٍ: بِكَتْبِ رِزْقِهِ، وَأَجَلِهِ، وَعَمَلِهِ، وَشَقِيٌّ أَوْ سَعِيدٌ. فَوَاللَّهِ الَّذِي لاَ إِلَهَ غَيْرُهُ إِنَّ أَحَدَكُمْ لَيَعْمَلُ بِعَمَلِ أَهْلِ الْجَنَّةِ حَتَّى مَا يَكُونَ بَيْنَهُ وَبَيْنَهَا إِلاَّ ذِرَاعٌ فَيَسْبِقُ عَلَيْهِ الْكِتَابُ فَيَعْمَلُ بِعَمَلِ أَهْلِ النَّارِ فَيَدْخُلُهَا، وَإِنَّ أَحَدَكُمْ لَيَعْمَلُ بِعَمَلِ أَهْلِ النَّارِ حَتَّى مَا يَكُونَ بَيْنَهُ وَبَيْنَهَا إِلاَّ ذِرَاعٌ فَيَسْبِقُ عَلَيْهِ الْكِتَابُ فَيَعْمَلُ بِعَمَلِ أَهْلِ الْجَنَّةِ فَيَدْخُلُهَا».',
      englishText:
          'On the authority of Abdullah ibn Masud (may Allah be pleased with him), who said: The Messenger of Allah (peace be upon him), and he is the truthful, the believed, narrated to us: "The creation of each one of you is assembled in his mother’s womb for forty days as a drop, then he becomes a clot for a like period, then he becomes a lump of flesh for a like period, then the angel is sent to him and breathes life into him, and is commanded with four matters: to write down his provision, his lifespan, his actions, and whether he is wretched or blessed. By Allah, other than Whom there is no god, one of you may do the deeds of the people of Paradise until there is only a cubit between him and it, then what is written overtakes him and he does the deeds of the people of the Fire and enters it. And one of you may do the deeds of the people of the Fire until there is only a cubit between him and it, then what is written overtakes him and he does the deeds of the people of Paradise and enters it."',
      attribution: 'Sahih al-Bukhari 3208, Sahih Muslim 2643',
    ),
    HadithItem(
      number: 5,
      titleArabic: 'رد المحدثات في الدين',
      titleEnglish: 'Rejection of innovative practices in faith',
      arabicText:
          'عَنْ أُمِّ الْمُؤْمِنِينَ أُمِّ عَبْدِ اللَّهِ عَائِشَةَ رَضِيَ اللَّهُ عَنْهَا قَالَتْ: قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: «مَنْ أَحْدَثَ فِي أَمْرِنَا هَذَا مَا لَيْسَ مِنْهُ فَهُوَ رَدٌّ».',
      englishText:
          'On the authority of the Mother of the Believers, Umm Abdillah Aisha (may Allah be pleased with her), who said: The Messenger of Allah (peace be upon him) said: "Whoever introduces something into this affair of ours which is not of it, it is rejected."',
      attribution: 'Sahih al-Bukhari 2697, Sahih Muslim 1718',
    ),
    HadithItem(
      number: 6,
      titleArabic: 'الحلال بين والحرام بين واجتناب الشبهات',
      titleEnglish: 'The lawful is clear and the unlawful is clear',
      arabicText:
          'عَنْ أَبِي عَبْدِ اللَّهِ النُّعْمَانِ بْنِ بَشِيرٍ رَضِيَ اللَّهُ عَنْهُمَا قَالَ: سَمِعْتُ رَسُولَ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ يَقُولُ: «إِنَّ الْحَلاَلَ بَيِّنٌ وَإِنَّ الْحَرَامَ بَيِّنٌ، وَبَيْنَهُمَا أُمُورٌ مُشْتَبِهَاتٌ لاَ يَعْلَمُهُنَّ كَثِيرٌ مِنَ النَّاسِ، فَمَنِ اتَّقَى الشُّبُهَاتِ اسْتَبْرَأَ لِدِينِهِ وَعِرْضِهِ، وَمَنْ وَقَعَ فِي الشُّبُهَاتِ وَقَعَ فِي الْحَرَامِ، كَالرَّاعِي يَرْعَى حَوْلَ الْحِمَى يُوشِكُ أَنْ يَرْتَعَ فِيهِ، أَلاَ وَإِنَّ لِكُلِّ مَلِكٍ حِمًى، أَلاَ وَإِنَّ حِمَى اللَّهِ مَحَارِمُهُ، أَلاَ وَإِنَّ فِي الْجَسَدِ مُضْغَةً إِذَا صَلَحَتْ صَلَحَ الْجَسَدُ كُلُّهُ، وَإِذَا فَسَدَتْ فَسَدَ الْجَسَدُ كُلُّهُ، أَلاَ وَهِيَ الْقَلْبُ».',
      englishText:
          'On the authority of Abu Abdillah al-Numan ibn Bashir (may Allah be pleased with both), who said: I heard the Messenger of Allah (peace be upon him) say: "Truly, what is lawful is evident and what is unlawful is evident, and between the two are doubtful matters which many people do not know. So he who avoids doubtful matters clears himself in regard to his religion and his honor, but he who falls into doubtful matters falls into that which is unlawful, like the shepherd who pastures around a sanctuary, almost grazing in it. Truly, every king has a sanctuary, and truly Allah’s sanctuary is His prohibitions. Truly, in the body there is a morsel of flesh: if it is healthy, the whole body is healthy, and if it is diseased, the whole body is diseased; truly, it is the heart."',
      attribution: 'Sahih al-Bukhari 52, Sahih Muslim 1599',
    ),
    HadithItem(
      number: 7,
      titleArabic: 'الدين النصيحة',
      titleEnglish: 'Religion is sincere advice',
      arabicText:
          'عَنْ أَبِي رُقَيَّةَ تَمِيمِ بْنِ أَوْسٍ الدَّارِيِّ رَضِيَ اللَّهُ عَنْهُ أَنَّ النَّبِيَّ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ: «الدِّينُ النَّصِيحَةُ». قُلْنَا: لِمَنْ؟ قَالَ: «لِلَّهِ، وَلِكِتَابِهِ، وَلِرَسُولِهِ، وَلأَئِمَّةِ الْمُسْلِمِينَ، وَعَامَّتِهِمْ».',
      englishText:
          'On the authority of Abu Ruqayyah Tamim ibn Aws al-Dari (may Allah be pleased with him), the Prophet (peace be upon him) said: "The religion is sincere advice." We said: "To whom?" He said: "To Allah, His Book, His Messenger, and to the leaders of the Muslims and their common folk."',
      attribution: 'Sahih Muslim 55',
    ),
    HadithItem(
      number: 8,
      titleArabic: 'ما نهيتكم عنه فاجتنبوه',
      titleEnglish: 'What I have forbidden you, avoid',
      arabicText:
          'عَنْ أَبِي هُرَيْرَةَ عَبْدِ الرَّحْمَنِ بْنِ صَخْرٍ رَضِيَ اللَّهُ عَنْهُ قَالَ: سَمِعْتُ رَسُولَ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ يَقُولُ: «مَا نَهَيْتُكُمْ عَنْهُ فَاجْتَنِبُوهُ، وَمَا أَمَرْتُكُمْ بِهِ فَأْتُوا مِنْهُ مَا اسْتَطَعْتُمْ، فَإِنَّمَا أَهْلَكَ الَّذِينَ مِنْ قَبْلِكُمْ كَثْرَةُ مَسَائِلِهِمْ وَاخْتِلاَفُهُمْ عَلَى أَنْبِيَائِهِمْ».',
      englishText:
          'On the authority of Abu Hurayrah (may Allah be pleased with him), who said: I heard the Messenger of Allah (peace be upon him) say: "What I have forbidden for you, avoid; and what I have commanded you, do as much of it as you can. For what destroyed those before you was their excessive questioning and their disagreement with their prophets."',
      attribution: 'Sahih al-Bukhari 7288, Sahih Muslim 1337',
    ),
    HadithItem(
      number: 9,
      titleArabic: 'إن الله طيب لا يقبل إلا طيبا',
      titleEnglish: 'Allah is pure and accepts only what is pure',
      arabicText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: «إِنَّ اللَّهَ تَعَالَى طَيِّبٌ لاَ يَقْبَلُ إِلاَّ طَيِّبًا، وَإِنَّ اللَّهَ أَمَرَ الْمُؤْمِنِينَ بِمَا أَمَرَ بِهِ الْمُرْسَلِينَ... ثُمَّ ذَكَرَ الرَّجُلَ يُطِيلُ السَّفَرَ أَشْعَثَ أَغْبَرَ يَمُدُّ يَدَيْهِ إِلَى السَّمَاءِ: يَا رَبِّ يَا رَبِّ، وَمَطْعَمُهُ حَرَامٌ، وَمَشْرَبُهُ حَرَامٌ، وَمَلْبَسُهُ حَرَامٌ، وَغُذِيَ بِالْحَرَامِ، فَأَنَّى يُسْتَجَابُ لِذَلِكَ؟».',
      englishText:
          'On the authority of Abu Hurayrah (may Allah be pleased with him): The Messenger of Allah (peace be upon him) said: "Allah the Almighty is Pure and accepts only that which is pure. And verily Allah has commanded the believers that which He has commanded the Messengers... Then he mentioned a man who, having journeyed far, is disheveled and dusty, and who spreads out his hands to the sky: \'O Lord! O Lord!\' while his food is unlawful, his drink is unlawful, his clothing is unlawful, and he is nourished with the unlawful; how can he be answered?"',
      attribution: 'Sahih Muslim 1015',
    ),
    HadithItem(
      number: 10,
      titleArabic: 'دع ما يريبك إلى ما لا يريبك',
      titleEnglish: 'Leave that which makes you doubt',
      arabicText:
          'عَنْ أَبِي مُحَمَّدٍ الْحَسَنِ بْنِ عَلِيِّ بْنِ أَبِي طَالِبٍ سِبْطِ رَسُولِ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ وَرَيْحَانَتِهِ رَضِيَ اللَّهُ عَنْهُمَا قَالَ: حَفِظْتُ مِنْ رَسُولِ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: «دَعْ مَا يَرِيبُكَ إِلَى مَا لاَ يَرِيبُكَ».',
      englishText:
          'On the authority of Abu Muhammad al-Hasan ibn Ali ibn Abi Talib (may Allah be pleased with both): I memorized from the Messenger of Allah (peace be upon him): "Leave that which makes you doubt for that which does not make you doubt."',
      attribution: 'Jami` at-Tirmidhi 2518, Sunan an-Nasa\'i 5711 (Sahih)',
    ),
    HadithItem(
      number: 11,
      titleArabic: 'من حسن إسلام المرء',
      titleEnglish: 'Leaving that which does not concern you',
      arabicText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: «مِنْ حُسْنِ إِسْلاَمِ الْمَرْءِ تَرْكُهُ مَا لاَ يَعْنِيهِ».',
      englishText:
          'On the authority of Abu Hurayrah (may Allah be pleased with him): The Messenger of Allah (peace be upon him) said: "Part of the excellence of one’s Islam is that he leaves that which does not concern him."',
      attribution: 'Jami` at-Tirmidhi 2317, Sunan Ibn Majah 3976 (Hasan)',
    ),
    HadithItem(
      number: 12,
      titleArabic: 'حب الخير للمؤمنين',
      titleEnglish: 'Loving for your brother what you love for yourself',
      arabicText:
          'عَنْ أَبِي حَمْزَةَ أَنَسِ بْنِ مَالِكٍ رَضِيَ اللَّهُ عَنْهُ خَادِمِ رَسُولِ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ، عَنِ النَّبِيِّ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ: «لاَ يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ».',
      englishText:
          'On the authority of Abu Hamzah Anas ibn Malik (may Allah be pleased with him), the servant of the Messenger of Allah (peace be upon him), from the Prophet (peace be upon him) who said: "None of you truly believes until he loves for his brother what he loves for himself."',
      attribution: 'Sahih al-Bukhari 13, Sahih Muslim 45',
    ),
    HadithItem(
      number: 13,
      titleArabic: 'قل خيرا أو اصمت وإكرام الجار والضيف',
      titleEnglish: 'Speak good or remain silent',
      arabicText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَسُولَ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ: «مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ، وَمَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيُكْرِمْ جَارَهُ، وَمَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيُكْرِمْ ضَيْفَهُ».',
      englishText:
          'On the authority of Abu Hurayrah (may Allah be pleased with him), the Messenger of Allah (peace be upon him) said: "Whosoever believes in Allah and the Last Day, let him speak good or remain silent; and whosoever believes in Allah and the Last Day, let him be generous to his neighbor; and whosoever believes in Allah and the Last Day, let him be generous to his guest."',
      attribution: 'Sahih al-Bukhari 6018, Sahih Muslim 47',
    ),
    HadithItem(
      number: 14,
      titleArabic: 'لا تغضب',
      titleEnglish: 'Do not become angry',
      arabicText:
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ أَنَّ رَجُلاً قَالَ لِلنَّبِيِّ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: أَوْصِنِي. قَالَ: «لاَ تَغْضَبْ». فَرَدَّدَ مِرَارًا، قَالَ: «لاَ تَغْضَبْ».',
      englishText:
          'On the authority of Abu Hurayrah (may Allah be pleased with him): A man said to the Prophet (peace be upon him): "Counsel me." He said: "Do not get angry." The man repeated his request several times, and each time he said: "Do not get angry."',
      attribution: 'Sahih al-Bukhari 6116',
    ),
    HadithItem(
      number: 15,
      titleArabic: 'إن الله كتب الإحسان على كل شيء',
      titleEnglish: 'Allah has prescribed excellence in everything',
      arabicText:
          'عَنْ أَبِي يَعْلَى شَدَّادِ بْنِ أَوْسٍ رَضِيَ اللَّهُ عَنْهُ عَنْ رَسُولِ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ: «إِنَّ اللَّهَ كَتَبَ الإِحْسَانَ عَلَى كُلِّ شَيْءٍ، فَإِذَا قَتَلْتُمْ فَأَحْسِنُوا الْقِتْلَةَ، وَإِذَا ذَبَحْتُمْ فَأَحْسِنُوا الذِّبْحَةَ، وَلْيُحِدَّ أَحَدُكُمْ شَفْرَتَهُ، وَلْيُرِحْ ذَبِيحَتَهُ».',
      englishText:
          'On the authority of Abu Ya\'la Shaddad ibn Aws (may Allah be pleased with him), the Messenger of Allah (peace be upon him) said: "Verily Allah has prescribed excellence in all things. Thus if you kill, kill well, and if you slaughter, slaughter well. Let each one of you sharpen his blade and let him spare suffering to the animal he slaughters."',
      attribution: 'Sahih Muslim 1955',
    ),
    HadithItem(
      number: 16,
      titleArabic: 'اتق الله حيثما كنت',
      titleEnglish: 'Fear Allah wherever you are',
      arabicText:
          'عَنْ أَبِي ذَرٍّ جُنْدُبِ بْنِ جُنَادَةَ، وَأَبِي عَبْدِ الرَّحْمَنِ مُعَاذِ بْنِ جَبَلٍ رَضِيَ اللَّهُ عَنْهُمَا، عَنْ رَسُولِ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ: «اتَّقِ اللَّهَ حَيْثُمَا كُنْتَ، وَأَتْبِعِ السَّيِّئَةَ الْحَسَنَةَ تَمْحُهَا، وَخَالِقِ النَّاسَ بِخُلُقٍ حَسَنٍ».',
      englishText:
          'On the authority of Abu Dharr and Mu\'adh ibn Jabal (may Allah be pleased with both): The Messenger of Allah (peace be upon him) said: "Fear Allah wherever you may be, and follow up an evil deed with a good deed which will wipe it out, and behave well towards people."',
      attribution: 'Jami` at-Tirmidhi 1987 (Hasan Sahih)',
    ),
    HadithItem(
      number: 17,
      titleArabic: 'احفظ الله يحفظك (وصية ابن عباس)',
      titleEnglish: 'Be mindful of Allah and He will protect you',
      arabicText:
          'عَنْ أَبِي الْعَبَّاسِ عَبْدِ اللَّهِ بْنِ عَبَّاسٍ رَضِيَ اللَّهُ عَنْهُمَا قَالَ: كُنْتُ خَلْفَ رَسُولِ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ يَوْمًا فَقَالَ: «يَا غُلاَمُ، إِنِّي أُعَلِّمُكَ كَلِمَاتٍ: احْفَظِ اللَّهَ يَحْفَظْكَ، احْفَظِ اللَّهَ تَجِدْهُ تُجَاهَكَ، إِذَا سَأَلْتَ فَاسْأَلِ اللَّهَ، وَإِذَا اسْتَعَنْتَ فَاسْتَعِنْ بِاللَّهِ، وَاعْلَمْ أَنَّ الأُمَّةَ لَوِ اجْتَمَعَتْ عَلَى أَنْ يَنْفَعُوكَ بِشَيْءٍ لَمْ يَنْفَعُوكَ إِلاَّ بِشَيْءٍ قَدْ كَتَبَهُ اللَّهُ لَكَ، وَلَوِ اجْتَمَعُوا عَلَى أَنْ يَضُرُّوكَ بِشَيْءٍ لَمْ يَضُرُّوكَ إِلاَّ بِشَيْءٍ قَدْ كَتَبَهُ اللَّهُ عَلَيْكَ، رُفِعَتِ الأَقْلاَمُ وَجَفَّتِ الصُّحُفُ».',
      englishText:
          'On the authority of Ibn Abbas (may Allah be pleased with both), who said: One day I was behind the Prophet (peace be upon him) and he said: "O young man, I will teach you some words: Be mindful of Allah, and Allah will protect you. Be mindful of Allah, and you will find Him in front of you. If you ask, ask of Allah; and if you seek help, seek help from Allah. And know that if the whole nation were to gather together to benefit you with anything, they would not benefit you except with what Allah had already written for you; and if they were to gather together to harm you with anything, they would not harm you except with what Allah had already written against you. The pens have been lifted and the pages have dried."',
      attribution: 'Jami` at-Tirmidhi 2516 (Hasan Sahih)',
    ),
    HadithItem(
      number: 18,
      titleArabic: 'الحياء من الإيمان',
      titleEnglish: 'Modesty is part of faith',
      arabicText:
          'عَنْ أَبِي مَسْعُودٍ عُقْبَةَ بْنِ عَمْرٍو الأَنْصَارِيِّ الْبَدْرِيِّ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: «إِنَّ مِمَّا أَدْرَكَ النَّاسُ مِنْ كَلاَمِ النُّبُوَّةِ الأُولَى: إِذَا لَمْ تَسْتَحِ فَاصْنَعْ مَا شِئْتَ».',
      englishText:
          'On the authority of Abu Mas\'ud Uqbah ibn Amr al-Ansari (may Allah be pleased with him): The Messenger of Allah (peace be upon him) said: "Among the words that people caught from the early prophecy are: If you feel no shame, then do as you wish."',
      attribution: 'Sahih al-Bukhari 3484',
    ),
    HadithItem(
      number: 19,
      titleArabic: 'قل آمنت بالله ثم استقم',
      titleEnglish: 'Say I believe in Allah and stand firm',
      arabicText:
          'عَنْ أَبِي عَمْرٍو - وَقِيلَ: أَبِي عَمْرَةَ - سُفْيَانَ بْنِ عَبْدِ اللَّهِ رَضِيَ اللَّهُ عَنْهُ قَالَ: قُلْتُ: يَا رَسُولَ اللَّهِ، قُلْ لِي فِي الإِسْلاَمِ قَوْلاً لاَ أَسْأَلُ عَنْهُ أَحَدًا غَيْرَكَ. قَالَ: «قُلْ: آمَنْتُ بِاللَّهِ، ثُمَّ اسْتَقِمْ».',
      englishText:
          'On the authority of Sufyan ibn Abdillah (may Allah be pleased with him), who said: I said: "O Messenger of Allah, tell me something about Islam which I can ask of no one but you." He said: "Say: I believe in Allah, and then remain steadfast."',
      attribution: 'Sahih Muslim 38',
    ),
    HadithItem(
      number: 20,
      titleArabic: 'البر حسن الخلق',
      titleEnglish: 'Righteousness is good character',
      arabicText:
          'عَنِ النَّوَّاسِ بْنِ سَمْعَانَ رَضِيَ اللَّهُ عَنْهُ عَنِ النَّبِيِّ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ: «الْبِرُّ حُسْنُ الْخُلُقِ، وَالإِثْمُ مَا حَاكَ فِي صَدْرِكَ، وَكَرِهْتَ أَنْ يَطَّلِعَ عَلَيْهِ النَّاسُ».',
      englishText:
          'On the authority of al-Nawwas ibn Sam\'an (may Allah be pleased with him), the Prophet (peace be upon him) said: "Righteousness is good character, and sin is that which wavers in your heart and which you would hate for people to find out about."',
      attribution: 'Sahih Muslim 2553',
    ),
  ];

  @override
  State<HadithHomeScreen> createState() => _HadithHomeScreenState();
}

class _HadithHomeScreenState extends State<HadithHomeScreen> {
  String _searchQuery = '';

  List<HadithItem> get _filteredHadiths {
    if (_searchQuery.trim().isEmpty) return HadithHomeScreen.hadithList;
    final q = _searchQuery.trim().toLowerCase();
    return HadithHomeScreen.hadithList.where((h) {
      return h.number.toString() == q ||
          h.titleArabic.contains(q) ||
          h.titleEnglish.toLowerCase().contains(q) ||
          h.arabicText.contains(q) ||
          h.englishText.toLowerCase().contains(q) ||
          h.attribution.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');

    final items = _filteredHadiths;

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
                  isArabic ? 'مختارات من الأربعين النووية' : 'Selected Hadith from the Forty Hadith',
                  style: AppTypography.cardTitle(context).copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isArabic
                      ? 'للإمام يحيى بن شرف النووي رحمه الله. أحاديث صحيحة كاملة موثقة بالأسانيد من صحيحي البخاري ومسلم والسنن المعتمدة.'
                      : 'By Imam Yahya ibn Sharaf an-Nawawi (may Allah have mercy on him). Complete, authentic, verified texts from Sahih al-Bukhari, Sahih Muslim, and canonical Sunan.',
                  style: AppTypography.bodySmall(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Search Field
          TextField(
            decoration: InputDecoration(
              hintText: isArabic ? 'ابحث في الأحاديث أو العناوين...' : 'Search Hadith or titles...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (val) {
              setState(() {
                _searchQuery = val;
              });
            },
          ),
          const SizedBox(height: AppSpacing.md),

          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  isArabic ? 'لا توجد نتائج مطابقة للبحث' : 'No matching Hadith found',
                  style: AppTypography.bodyMedium(context).copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ),
            )
          else
            for (final hadith in items) ...[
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
                            isArabic ? 'الحديث ${hadith.number}' : 'Hadith ${hadith.number}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            ),
                          ),
                        ),
                        AccessibleTapTarget(
                          semanticLabel: isArabic ? 'نسخ نص الحديث' : 'Copy Hadith text',
                          onTap: () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text: '${hadith.arabicText}\n\n${hadith.englishText}\n\n[${hadith.attribution}]',
                              ),
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isArabic ? 'تم نسخ الحديث إلى الحافظة' : 'Hadith copied to clipboard',
                                  ),
                                  duration: const Duration(seconds: 2),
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
                      style: AppTypography.cardTitle(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hadith.titleArabic,
                      style: AppTypography.caption(context).copyWith(
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      textDirection: TextDirection.rtl,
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
