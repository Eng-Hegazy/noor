import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/data/repositories/daily_sunnah_repository.dart';
import 'package:noor/features/sharing/presentation/screens/sharing_home_screen.dart';

Widget _buildSharingTestApp({
  Locale locale = const Locale('en'),
  ShareCardPayload? payload,
}) {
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
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SharingHomeScreen (WP-4.3 Card Generator)', () {
    testWidgets('renders card generator, authentic Hadith, and copy button', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_buildSharingTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Islamic Card Generator'), findsOneWidget);
      expect(find.textContaining('Do not belittle any good deed, even if it be meeting your brother with a cheerful face.'), findsOneWidget);
      expect(find.textContaining('NOOR • تطبيق نور'), findsOneWidget);
      expect(find.text('Copy Formatted Text to Share'), findsOneWidget);
    });

    testWidgets('cycles to next and previous cards upon navigation tap', (tester) async {
      await tester.pumpWidget(_buildSharingTestApp());
      await tester.pumpAndSettle();

      final firstHadith = DailySunnahRepository.verifiedCollection[0].arabicText;
      final secondHadith = DailySunnahRepository.verifiedCollection[1].arabicText;

      expect(find.textContaining(firstHadith), findsOneWidget);

      // Tap Next
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.textContaining(secondHadith), findsOneWidget);

      // Tap Previous
      await tester.tap(find.text('Previous'));
      await tester.pumpAndSettle();

      expect(find.textContaining(firstHadith), findsOneWidget);
    });

    testWidgets('initializes with specific Hadith payload directly instead of defaulting to item #1', (tester) async {
      const customPayload = ShareCardPayload(
        contentType: ShareContentType.hadith,
        hadithNumber: 42,
        arabicText: 'إِنَّ اللَّهَ كَتَبَ الإِحْسَانَ عَلَى كُلِّ شَيْءٍ',
        englishText: 'Verily Allah has prescribed excellence in everything',
        reference: 'Sahih Muslim 1955',
        narratorArabic: 'الحديث 17 • في الإحسان',
        narratorEnglish: 'Hadith 17 • On Excellence',
      );

      await tester.pumpWidget(_buildSharingTestApp(payload: customPayload));
      await tester.pumpAndSettle();

      expect(find.textContaining('إِنَّ اللَّهَ كَتَبَ الإِحْسَانَ'), findsOneWidget);
      expect(find.textContaining('Sahih Muslim 1955'), findsOneWidget);
      expect(find.textContaining('On Excellence'), findsOneWidget);
    });

    testWidgets('defaults to Split Mode for Quran range with 4 or more verses', (tester) async {
      const quranPayload = ShareCardPayload(
        contentType: ShareContentType.ayah,
        surahNumber: 1,
        surahNameArabic: 'الفاتحة',
        surahNameEnglish: 'Al-Fatihah',
        startAyah: 1,
        endAyah: 4,
        verseList: [
          ShareAyahVerse(ayahNumber: 1, arabicText: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'),
          ShareAyahVerse(ayahNumber: 2, arabicText: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ'),
          ShareAyahVerse(ayahNumber: 3, arabicText: 'الرَّحْمَٰنِ الرَّحِيمِ'),
          ShareAyahVerse(ayahNumber: 4, arabicText: 'مَالِكِ يَوْمِ الدِّينِ'),
        ],
      );

      await tester.pumpWidget(_buildSharingTestApp(payload: quranPayload));
      await tester.pumpAndSettle();

      // In split mode, first ayah of the range is displayed
      expect(find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'), findsOneWidget);
      // Pagination indicates 1 of 4 cards
      expect(find.text('1 / 4'), findsOneWidget);
    });

    testWidgets('copies formatted text and shows SnackBar when tapped', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      String? copiedString;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall methodCall) async {
          if (methodCall.method == 'Clipboard.setData') {
            final args = methodCall.arguments as Map;
            copiedString = args['text'] as String?;
            return null;
          }
          return null;
        },
      );

      await tester.pumpWidget(_buildSharingTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Copy Formatted Text to Share'));
      await tester.pumpAndSettle();

      expect(find.text('Formatted Hadith text copied to clipboard!'), findsOneWidget);
      expect(copiedString, isNotNull);
      expect(copiedString, contains('﷽'));
      expect(copiedString, contains('Do not belittle any good deed, even if it be meeting your brother with a cheerful face.'));
      expect(copiedString, contains('Sahih Muslim 2626'));
    });

    testWidgets('copies full range text via dedicated button when in Split Mode for multi-verse range', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      String? copiedString;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall methodCall) async {
          if (methodCall.method == 'Clipboard.setData') {
            final args = methodCall.arguments as Map;
            copiedString = args['text'] as String?;
            return null;
          }
          return null;
        },
      );

      const quranPayload = ShareCardPayload(
        contentType: ShareContentType.ayah,
        surahNumber: 1,
        surahNameArabic: 'الفاتحة',
        surahNameEnglish: 'Al-Fatihah',
        startAyah: 1,
        endAyah: 4,
        arabicText: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ﴿١﴾ الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ ﴿٢﴾ الرَّحْمَٰنِ الرَّحِيمِ ﴿٣﴾ مَالِكِ يَوْمِ الدِّينِ ﴿٤﴾',
        englishText: 'In the name of Allah, Most Gracious, Most Merciful.',
        reference: 'Surah Al-Fatihah [1:1-4]',
        narratorArabic: 'سورة الفاتحة • الآيات 1-4',
        narratorEnglish: 'Surah Al-Fatihah • Ayat 1-4',
        verseList: [
          ShareAyahVerse(ayahNumber: 1, arabicText: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ﴿١﴾'),
          ShareAyahVerse(ayahNumber: 2, arabicText: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ ﴿٢﴾'),
          ShareAyahVerse(ayahNumber: 3, arabicText: 'الرَّحْمَٰنِ الرَّحِيمِ ﴿٣﴾'),
          ShareAyahVerse(ayahNumber: 4, arabicText: 'مَالِكِ يَوْمِ الدِّينِ ﴿٤﴾'),
        ],
      );

      await tester.pumpWidget(_buildSharingTestApp(payload: quranPayload, locale: const Locale('en')));
      await tester.pumpAndSettle();

      expect(find.text('Copy Full Selected Range (4 verses)'), findsOneWidget);

      await tester.tap(find.text('Copy Full Selected Range (4 verses)'));
      await tester.pumpAndSettle();

      expect(find.text('Full selected Quran range copied to clipboard!'), findsOneWidget);
      expect(copiedString, isNotNull);
      expect(copiedString, contains('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ﴿١﴾'));
      expect(copiedString, contains('مَالِكِ يَوْمِ الدِّينِ ﴿٤﴾'));
      expect(copiedString, contains('Surah Al-Fatihah [1:1-4]'));
    });

    testWidgets('shows Quran verse picker ActionChip when Ayah content type is selected', (tester) async {
      await tester.pumpWidget(_buildSharingTestApp());
      await tester.pumpAndSettle();

      // Switch to Quran (Ayah)
      await tester.tap(find.text('Ayah'));
      await tester.pumpAndSettle();

      expect(find.text('Select Ayah / Range from Holy Quran'), findsOneWidget);
    });
  });
}
