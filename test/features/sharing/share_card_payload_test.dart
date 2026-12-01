import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/widgets/ayah_rosette.dart';
import 'package:noor/data/repositories/nawawi_forty_collection.dart';
import 'package:noor/features/sharing/presentation/screens/sharing_home_screen.dart';

Widget _buildSharingAppWithPayload(ShareCardPayload payload, {Locale locale = const Locale('ar')}) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.light(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: SharingHomeScreen(initialPayload: payload),
    ),
  );
}

void main() {
  group('ShareCardPayload Integration Tests', () {
    testWidgets('renders specific non-first Hadith when passed via ShareCardPayload', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final specificHadith = verifiedNawawiHadithCollection.firstWhere((h) => h.number == 7);

      final payload = ShareCardPayload(
        contentType: ShareContentType.hadith,
        hadithNumber: 7,
        hadithItem: specificHadith,
        arabicText: specificHadith.arabicText,
        reference: specificHadith.attribution,
        narratorArabic: 'الحديث السابع',
      );

      await tester.pumpWidget(_buildSharingAppWithPayload(payload, locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Must display Hadith 7 and NOT default to Hadith 1
      expect(find.textContaining('الدِّينُ النَّصِيحَةُ'), findsOneWidget);
      expect(find.textContaining('Sahih Muslim 55'), findsOneWidget);
      expect(find.textContaining('تَمِيمِ بْنِ أَوْسٍ'), findsOneWidget);
      expect(find.textContaining('الحديث السابع'), findsOneWidget);
      expect(find.textContaining('إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ'), findsNothing);
    });

    testWidgets('renders arbitrary multi-ayah Quran range without defaulting or truncation', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      const multiVerseArabic = 'وَإِذَا سَأَلَكَ عِبَادِي عَنِّي فَإِنِّي قَرِيبٌ ۖ أُجِيبُ دَعْوَةَ الدَّاعِ إِذَا دَعَانِ ۞ فَلْيَسْتَجِيبُوا لِي وَلْيُؤْمِنُوا بِي لَعَلَّهُمْ يَرْشُدُونَ';

      const payload = ShareCardPayload(
        contentType: ShareContentType.ayah,
        surahNumber: 2,
        surahNameArabic: 'البقرة',
        surahNameEnglish: 'Al-Baqarah',
        startAyah: 186,
        endAyah: 186,
        arabicText: multiVerseArabic,
        englishText: 'And when My servants ask you concerning Me, indeed I am near.',
        reference: 'سورة البقرة [186]',
        narratorArabic: 'سورة البقرة • آية 186',
      );

      await tester.pumpWidget(_buildSharingAppWithPayload(payload, locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Must display the chosen ayah range and NOT default to Ayat al-Kursi or Ayah 1
      expect(find.textContaining('وَإِذَا سَأَلَكَ عِبَادِي عَنِّي فَإِنِّي قَرِيبٌ'), findsOneWidget);
      expect(find.textContaining('سورة البقرة [186]'), findsOneWidget);
      expect(find.textContaining('اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ'), findsNothing);
    });

    testWidgets('renders non-first contiguous range of at least six verses without truncation', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      // Range: Surah Al-Fatihah, Ayat 2 to 7 (6 verses, non-first selection starting from 2)
      final verses = [
        const ShareAyahVerse(ayahNumber: 2, arabicText: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ ﴿٢﴾'),
        const ShareAyahVerse(ayahNumber: 3, arabicText: 'الرَّحْمَٰنِ الرَّحِيمِ ﴿٣﴾'),
        const ShareAyahVerse(ayahNumber: 4, arabicText: 'مَالِكِ يَوْمِ الدِّينِ ﴿٤﴾'),
        const ShareAyahVerse(ayahNumber: 5, arabicText: 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ ﴿٥﴾'),
        const ShareAyahVerse(ayahNumber: 6, arabicText: 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ ﴿٦﴾'),
        const ShareAyahVerse(ayahNumber: 7, arabicText: 'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ ﴿٧﴾'),
      ];

      final fullArabic = verses.map((v) => v.arabicText).join(' ');

      final payload = ShareCardPayload(
        contentType: ShareContentType.ayah,
        surahNumber: 1,
        surahNameArabic: 'الفاتحة',
        surahNameEnglish: 'Al-Fatihah',
        startAyah: 2,
        endAyah: 7,
        arabicText: fullArabic,
        reference: 'سورة الفاتحة [2-7]',
        narratorArabic: 'سورة الفاتحة • الآيات 2-7',
        verseList: verses,
      );

      await tester.pumpWidget(_buildSharingAppWithPayload(payload, locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // 1. For long ranges (>= 4 verses), studio intelligently defaults to Split Mode for readability
      expect(find.text('بطاقة شاملة (كامل الآيات)'), findsOneWidget);
      expect(find.text('بطاقات مقسمة (6 بطاقات)'), findsOneWidget);
      expect(find.textContaining('الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ'), findsOneWidget);
      expect(find.byType(AyahRosette), findsOneWidget);
      expect(tester.widget<AyahRosette>(find.byType(AyahRosette)).ayahNumber, 2);
      expect(find.textContaining('سورة الفاتحة [2] (1/6)'), findsOneWidget);
      expect(find.text('1 / 6'), findsOneWidget);

      // Verify non-first start: Ayah 1 is NOT present
      expect(find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'), findsNothing);

      // 2. User can switch to Combined Mode if desired
      await tester.tap(find.text('بطاقة شاملة (كامل الآيات)'));
      await tester.pumpAndSettle();

      // In Combined Mode, all 6 verses are rendered together without truncation, and tip is displayed
      expect(find.textContaining('الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ'), findsOneWidget);
      expect(find.textContaining('اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ'), findsOneWidget);
      expect(find.textContaining('وَلَا الضَّالِّينَ'), findsOneWidget);
      expect(find.textContaining('سورة الفاتحة [2-7]'), findsOneWidget);
      expect(find.textContaining('يُفضّل استخدام "البطاقات المقسمة"'), findsOneWidget);

      // 3. User switches back to Split Mode
      await tester.tap(find.text('بطاقات مقسمة (6 بطاقات)'));
      await tester.pumpAndSettle();

      // 4. Tap Next to traverse to Ayah 3
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();

      expect(find.textContaining('الرَّحْمَٰنِ الرَّحِيمِ'), findsOneWidget);
      expect(find.byType(AyahRosette), findsOneWidget);
      expect(tester.widget<AyahRosette>(find.byType(AyahRosette)).ayahNumber, 3);
      expect(find.textContaining('سورة الفاتحة [3] (2/6)'), findsOneWidget);
      expect(find.text('2 / 6'), findsOneWidget);

      // 5. In Split mode, tapping "نسخ كامل النطاق المختار" copies all 6 verses together
      String? copiedRangeString;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall methodCall) async {
          if (methodCall.method == 'Clipboard.setData') {
            final args = methodCall.arguments as Map;
            copiedRangeString = args['text'] as String?;
            return null;
          }
          return null;
        },
      );

      expect(find.text('نسخ كامل النطاق المختار (6 آيات)'), findsOneWidget);
      await tester.tap(find.text('نسخ كامل النطاق المختار (6 آيات)'));
      await tester.pumpAndSettle();

      expect(find.text('تم نسخ كامل النطاق المختار بنجاح إلى الحافظة!'), findsOneWidget);
      expect(copiedRangeString, isNotNull);
      expect(copiedRangeString, contains('الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ'));
      expect(copiedRangeString, contains('وَلَا الضَّالِّينَ'));
      expect(copiedRangeString, contains('سورة الفاتحة [2-7]'));
    });
  });
}
