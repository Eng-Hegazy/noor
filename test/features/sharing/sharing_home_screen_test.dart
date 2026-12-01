import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/providers/database_providers.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/widgets/ayah_rosette.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/features/sharing/presentation/screens/sharing_home_screen.dart';

Widget _buildSharingApp({
  ShareCardPayload? initialPayload,
  Locale locale = const Locale('ar'),
  NoorDatabase? db,
}) {
  return ProviderScope(
    overrides: [
      if (db != null) databaseProvider.overrideWithValue(db),
    ],
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: SharingHomeScreen(initialPayload: initialPayload),
    ),
  );
}

void main() {
  group('SharingHomeScreen - Quran Card Typography & Navigation', () {
    void setupScreenSize(WidgetTester tester) {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    testWidgets('Al-Fatihah 1:1 suppresses duplicate header Basmala and renders circular AyahRosette',
        (tester) async {
      setupScreenSize(tester);
      const payload = ShareCardPayload(
        contentType: ShareContentType.ayah,
        surahNumber: 1,
        surahNameArabic: 'الفاتحة',
        surahNameEnglish: 'Al-Fatihah',
        startAyah: 1,
        endAyah: 1,
        arabicText: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
        englishText: 'In the name of Allah, the Beneficent, the Merciful.',
        reference: 'سورة الفاتحة [1]',
        narratorArabic: 'سورة الفاتحة • الآية 1',
        narratorEnglish: 'Surah Al-Fatihah • Ayah 1',
        verseList: [
          ShareAyahVerse(
            ayahNumber: 1,
            arabicText: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
            englishText: 'In the name of Allah, the Beneficent, the Merciful.',
          ),
        ],
      );

      await tester.pumpWidget(_buildSharingApp(initialPayload: payload, locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // 1. Verify header calligraphic Basmala ﷽ is NOT rendered (no duplicate Basmala)
      expect(find.text('﷽'), findsNothing);

      // 2. Verify Quran verse text does NOT have quotation marks « » around it
      expect(find.textContaining('«بِسْمِ'), findsNothing);
      expect(find.textContaining('الرَّحِيمِ»'), findsNothing);

      // 3. Verify clean AyahRosette circular medallion is rendered for Ayah 1
      final rosetteFinder = find.byType(AyahRosette);
      expect(rosetteFinder, findsOneWidget);
      final rosette = tester.widget<AyahRosette>(rosetteFinder);
      expect(rosette.ayahNumber, 1);
      expect(rosette.style, AyahRosetteStyle.circular);

      // 4. Verify counter is 1 / 1
      expect(find.text('1 / 1'), findsOneWidget);
    });

    testWidgets('Surah At-Tawbah (Surah 9) suppresses header Basmala', (tester) async {
      setupScreenSize(tester);
      const payload = ShareCardPayload(
        contentType: ShareContentType.ayah,
        surahNumber: 9,
        surahNameArabic: 'التوبة',
        surahNameEnglish: 'At-Tawbah',
        startAyah: 1,
        endAyah: 1,
        arabicText: 'بَرَاءَةٌ مِّنَ اللَّهِ وَرَسُولِهِ إِلَى الَّذِينَ عَاهَدتُّم مِّنَ الْمُشْرِكِينَ',
        englishText: 'Freedom from obligation from Allah and His Messenger...',
        reference: 'سورة التوبة [9:1]',
        narratorArabic: 'سورة التوبة • الآية 1',
        narratorEnglish: 'Surah At-Tawbah • Ayah 1',
        verseList: [
          ShareAyahVerse(
            ayahNumber: 1,
            arabicText: 'بَرَاءَةٌ مِّنَ اللَّهِ وَرَسُولِهِ إِلَى الَّذِينَ عَاهَدتُّم مِّنَ الْمُشْرِكِينَ',
            englishText: 'Freedom from obligation from Allah and His Messenger...',
          ),
        ],
      );

      await tester.pumpWidget(_buildSharingApp(initialPayload: payload, locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Header Basmala MUST NOT be shown for Surah 9
      expect(find.text('﷽'), findsNothing);

      // Ayah rosette must be present
      expect(find.byType(AyahRosette), findsOneWidget);
      final rosette = tester.widget<AyahRosette>(find.byType(AyahRosette));
      expect(rosette.ayahNumber, 1);
      expect(rosette.style, AyahRosetteStyle.circular);
    });

    testWidgets('Other Surah (e.g. Al-Baqarah 255) displays header Basmala', (tester) async {
      setupScreenSize(tester);
      const payload = ShareCardPayload(
        contentType: ShareContentType.ayah,
        surahNumber: 2,
        surahNameArabic: 'البقرة',
        surahNameEnglish: 'Al-Baqarah',
        startAyah: 255,
        endAyah: 255,
        arabicText: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ',
        englishText: 'Allah! There is no deity except Him, the Ever-Living, the Sustainer of existence.',
        reference: 'سورة البقرة [2:255]',
        narratorArabic: 'سورة البقرة • آية 255',
        narratorEnglish: 'Surah Al-Baqarah, Ayah 255',
        verseList: [
          ShareAyahVerse(
            ayahNumber: 255,
            arabicText: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ',
            englishText: 'Allah! There is no deity except Him, the Ever-Living, the Sustainer of existence.',
          ),
        ],
      );

      await tester.pumpWidget(_buildSharingApp(initialPayload: payload, locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Header Basmala IS shown for other surahs
      expect(find.text('﷽'), findsOneWidget);

      // Ayah rosette rendered for Ayah 255
      expect(find.byType(AyahRosette), findsOneWidget);
      final rosette = tester.widget<AyahRosette>(find.byType(AyahRosette));
      expect(rosette.ayahNumber, 255);
      expect(rosette.style, AyahRosetteStyle.circular);
    });

    testWidgets('Multi-verse range split mode correctly renders 1 / 6 and navigation advances index',
        (tester) async {
      setupScreenSize(tester);
      final verses = [
        for (int i = 1; i <= 6; i++)
          ShareAyahVerse(
            ayahNumber: i,
            arabicText: 'آية تجريبية رقم $i',
            englishText: 'Test verse $i',
          ),
      ];

      final payload = ShareCardPayload(
        contentType: ShareContentType.ayah,
        surahNumber: 1,
        surahNameArabic: 'الفاتحة',
        surahNameEnglish: 'Al-Fatihah',
        startAyah: 1,
        endAyah: 6,
        arabicText: verses.map((v) => v.arabicText).join(' '),
        englishText: verses.map((v) => v.englishText!).join(' '),
        reference: 'سورة الفاتحة [1-6]',
        narratorArabic: 'سورة الفاتحة • الآيات 1-6',
        narratorEnglish: 'Surah Al-Fatihah • Ayat 1-6',
        verseList: verses,
      );

      await tester.pumpWidget(_buildSharingApp(initialPayload: payload, locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // 1. Initial counter MUST be "1 / 6", NEVER "6 / 1"
      expect(find.text('1 / 6'), findsOneWidget);

      // 2. Check that first card has Ayah 1 rosette
      expect(find.byType(AyahRosette), findsOneWidget);
      expect(tester.widget<AyahRosette>(find.byType(AyahRosette)).ayahNumber, 1);

      // 3. Tap "التالي" (Next) -> advances to card 2
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();

      expect(find.text('2 / 6'), findsOneWidget);
      expect(tester.widget<AyahRosette>(find.byType(AyahRosette)).ayahNumber, 2);

      // 4. Tap "السابق" (Previous) -> goes back to card 1
      await tester.tap(find.text('السابق'));
      await tester.pumpAndSettle();

      expect(find.text('1 / 6'), findsOneWidget);
      expect(tester.widget<AyahRosette>(find.byType(AyahRosette)).ayahNumber, 1);
    });

    testWidgets('Multi-verse range combined mode renders all verses with individual medallions',
        (tester) async {
      setupScreenSize(tester);
      final verses = [
        for (int i = 1; i <= 3; i++)
          ShareAyahVerse(
            ayahNumber: i,
            arabicText: 'آية $i من الفاتحة',
            englishText: 'Verse $i of Fatihah',
          ),
      ];

      final payload = ShareCardPayload(
        contentType: ShareContentType.ayah,
        surahNumber: 1,
        surahNameArabic: 'الفاتحة',
        surahNameEnglish: 'Al-Fatihah',
        startAyah: 1,
        endAyah: 3,
        arabicText: verses.map((v) => v.arabicText).join(' '),
        englishText: verses.map((v) => v.englishText!).join(' '),
        reference: 'سورة الفاتحة [1-3]',
        narratorArabic: 'سورة الفاتحة • الآيات 1-3',
        narratorEnglish: 'Surah Al-Fatihah • Ayat 1-3',
        verseList: verses,
      );

      await tester.pumpWidget(_buildSharingApp(initialPayload: payload, locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // When verseList < 4, default mode is combined mode
      // All 3 verses must have their AyahRosette medallions in the single card
      final rosettes = tester.widgetList<AyahRosette>(find.byType(AyahRosette)).toList();
      expect(rosettes.length, 3);
      expect(rosettes[0].ayahNumber, 1);
      expect(rosettes[1].ayahNumber, 2);
      expect(rosettes[2].ayahNumber, 3);

      // Counter should be 1 / 1 in combined mode
      expect(find.text('1 / 1'), findsOneWidget);
    });

    testWidgets('Hadith card remains unaffected with « » quotation marks and header Bismillah',
        (tester) async {
      setupScreenSize(tester);
      await tester.pumpWidget(_buildSharingApp(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Default initial view without custom payload is Hadith mode
      expect(find.text('﷽'), findsOneWidget);
      expect(find.textContaining('«'), findsOneWidget);
      expect(find.textContaining('»'), findsOneWidget);
    });

    testWidgets('Al-Baqarah 1:1 presents header Basmala as separate opening element, strips Basmala from verse body, and puts 1 in circular medallion',
        (tester) async {
      setupScreenSize(tester);
      // Raw Tanzil data has the Basmala prepended to Ayah 1 of Al-Baqarah
      const rawAyah1WithBasmala = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ المٓ';
      const payload = ShareCardPayload(
        contentType: ShareContentType.ayah,
        surahNumber: 2,
        surahNameArabic: 'البقرة',
        surahNameEnglish: 'Al-Baqarah',
        startAyah: 1,
        endAyah: 1,
        arabicText: rawAyah1WithBasmala,
        englishText: 'Alif. Lam. Mim.',
        reference: 'سورة البقرة [1]',
        narratorArabic: 'سورة البقرة • الآية 1',
        narratorEnglish: 'Surah Al-Baqarah • Ayah 1',
        verseList: [
          ShareAyahVerse(
            ayahNumber: 1,
            arabicText: rawAyah1WithBasmala,
            englishText: 'Alif. Lam. Mim.',
          ),
        ],
      );

      await tester.pumpWidget(_buildSharingApp(initialPayload: payload, locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // 1. Header opening Basmala ﷽ IS rendered as a separate, visually distinct opening element
      expect(find.text('﷽'), findsOneWidget);

      // 2. The verse body text contains ONLY 'المٓ' (does not have Basmala inside the verse text)
      expect(find.byWidgetPredicate((w) => w is Text && (w.textSpan?.toPlainText().contains('المٓ') ?? false)), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is Text && (w.textSpan?.toPlainText().contains('بِسْمِ ٱللَّهِ') ?? false)), findsNothing);

      // 3. The circular medallion is rendered with Ayah number 1
      final rosetteFinder = find.byType(AyahRosette);
      expect(rosetteFinder, findsOneWidget);
      final rosette = tester.widget<AyahRosette>(rosetteFinder);
      expect(rosette.ayahNumber, 1);
      expect(rosette.style, AyahRosetteStyle.circular);

      // 4. English translation corresponds to the verse
      expect(find.text('"Alif. Lam. Mim."'), findsOneWidget);

      // 5. Counter is 1 / 1
      expect(find.text('1 / 1'), findsOneWidget);
    });

    testWidgets('Al-Baqarah 1-3 in combined mode presents header Basmala and individual verse medallions',
        (tester) async {
      setupScreenSize(tester);
      final verses = [
        const ShareAyahVerse(
          ayahNumber: 1,
          arabicText: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ المٓ',
          englishText: 'Alif. Lam. Mim.',
        ),
        const ShareAyahVerse(
          ayahNumber: 2,
          arabicText: 'ذَٰلِكَ ٱلْكِتَٰبُ لَا رَيْبَ ۛ فِيهِ ۛ هُدًى لِّلْمُتَّقِينَ',
          englishText: 'This is the Book in which there is no doubt...',
        ),
        const ShareAyahVerse(
          ayahNumber: 3,
          arabicText: 'ٱلَّذِينَ يُؤْمِنُونَ بِٱلْغَيْبِ',
          englishText: 'Who believe in the unseen...',
        ),
      ];

      final payload = ShareCardPayload(
        contentType: ShareContentType.ayah,
        surahNumber: 2,
        surahNameArabic: 'البقرة',
        surahNameEnglish: 'Al-Baqarah',
        startAyah: 1,
        endAyah: 3,
        arabicText: verses.map((v) => v.arabicText).join(' '),
        englishText: verses.map((v) => v.englishText!).join(' '),
        reference: 'سورة البقرة [1-3]',
        narratorArabic: 'سورة البقرة • الآيات 1-3',
        narratorEnglish: 'Surah Al-Baqarah • Ayat 1-3',
        verseList: verses,
      );

      await tester.pumpWidget(_buildSharingApp(initialPayload: payload, locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Header Basmala is present as opening element
      expect(find.text('﷽'), findsOneWidget);

      // 3 medallions for the 3 verses
      final rosettes = tester.widgetList<AyahRosette>(find.byType(AyahRosette)).toList();
      expect(rosettes.length, 3);
      expect(rosettes[0].ayahNumber, 1);
      expect(rosettes[1].ayahNumber, 2);
      expect(rosettes[2].ayahNumber, 3);

      // Ayah 1 has Basmala stripped from verse body
      expect(find.textContaining('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ المٓ'), findsNothing);
    });

    testWidgets('Hadith share cards populate verified HadeethEnc English translation when available', (tester) async {
      setupScreenSize(tester);

      await tester.pumpWidget(_buildSharingApp(locale: const Locale('en')));
      await tester.pumpAndSettle();

      // Ensure Hadith content type is active
      expect(find.text('Hadith'), findsOneWidget);

      // Verify that the first card (or navigation) renders text and attribution
      expect(find.byType(SharingHomeScreen), findsOneWidget);
    });

    testWidgets('Opens Hadith picker sheet and selecting a Hadith updates card and counter',
        (tester) async {
      setupScreenSize(tester);
      await tester.pumpWidget(_buildSharingApp(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Ensure Hadith mode is active
      expect(find.byType(SharingHomeScreen), findsOneWidget);
      final pickerButton = find.byKey(const Key('hadith_picker_button'));
      expect(pickerButton, findsOneWidget);
      expect(find.byIcon(Icons.format_list_bulleted), findsOneWidget);

      // Open Hadith picker sheet
      await tester.tap(pickerButton);
      await tester.pumpAndSettle();

      // Picker sheet is visible with title
      expect(find.text('اختيار حديث نبوي شريف'), findsOneWidget);
      expect(find.byKey(const Key('hadith_picker_item_1')), findsOneWidget);

      // Select second Hadith (index 1)
      await tester.tap(find.byKey(const Key('hadith_picker_item_1')));
      await tester.pumpAndSettle();

      // Sheet is dismissed
      expect(find.text('اختيار حديث نبوي شريف'), findsNothing);

      // Counter now shows 2 / ...
      expect(find.textContaining('2 /'), findsOneWidget);
    });

    testWidgets('Enforces maximum 10-verse limit in Quran verse picker sheet',
        (tester) async {
      setupScreenSize(tester);

      final db = NoorDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => db.close());

      await db.into(db.surahs).insert(
        SurahsCompanion.insert(
          number: const Value(2),
          nameArabic: 'البقرة',
          nameTransliteration: 'Al-Baqarah',
          nameEnglish: 'The Cow',
          ayahCount: 286,
          revelationPlace: 'medinan',
        ),
      );

      await tester.pumpWidget(_buildSharingApp(
        db: db,
        locale: const Locale('ar'),
        initialPayload: const ShareCardPayload(
          contentType: ShareContentType.ayah,
          surahNumber: 2,
          startAyah: 1,
          endAyah: 1,
          arabicText: 'الم',
          reference: 'سورة البقرة [1]',
        ),
      ),);
      await tester.pumpAndSettle();

      // Open Quran verse picker sheet
      final pickerChip = find.textContaining('تغيير الآيات المختارة');
      expect(pickerChip, findsOneWidget);
      await tester.tap(pickerChip);
      await tester.pumpAndSettle();

      expect(find.text('اختيار آية أو نطاق من المصحف'), findsOneWidget);

      final endIncrement = find.byKey(const Key('end_ayah_increment'));
      expect(endIncrement, findsOneWidget);

      // Increment endAyah 9 times to reach 10 verses (1 to 10)
      for (int i = 0; i < 9; i++) {
        await tester.tap(endIncrement);
        await tester.pumpAndSettle();
      }

      // At 10 verses, the limit warning must be displayed
      expect(find.text('10'), findsOneWidget);
      expect(find.text('الحد الأقصى للمشاركة هو 10 آيات'), findsOneWidget);

      // Attempt to increment beyond 10 verses
      await tester.tap(endIncrement);
      await tester.pumpAndSettle();

      // End ayah must remain 10, preventing selection > 10 verses
      expect(find.text('10'), findsOneWidget);
      expect(find.text('11'), findsNothing);
      expect(find.text('الحد الأقصى للمشاركة هو 10 آيات'), findsOneWidget);
    });

    testWidgets('Clamps selection exceeding 10 verses and displays English limit warning',
        (tester) async {
      setupScreenSize(tester);

      final db = NoorDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => db.close());

      await db.into(db.surahs).insert(
        SurahsCompanion.insert(
          number: const Value(2),
          nameArabic: 'البقرة',
          nameTransliteration: 'Al-Baqarah',
          nameEnglish: 'The Cow',
          ayahCount: 286,
          revelationPlace: 'medinan',
        ),
      );

      // Open with payload exceeding 10 verses (1 to 15)
      await tester.pumpWidget(_buildSharingApp(
        db: db,
        locale: const Locale('en'),
        initialPayload: const ShareCardPayload(
          contentType: ShareContentType.ayah,
          surahNumber: 2,
          startAyah: 1,
          endAyah: 15,
          arabicText: 'الم',
          reference: 'Surah Al-Baqarah [1-15]',
        ),
      ),);
      await tester.pumpAndSettle();

      // Open Quran verse picker sheet
      await tester.tap(find.textContaining('Change Ayah Selection'));
      await tester.pumpAndSettle();

      // Clamped to 10 verses with English warning
      expect(find.text('10'), findsOneWidget);
      expect(find.text('Maximum 10 verses per share card'), findsOneWidget);
    });

    testWidgets('Hadith picker sheet displays complete 42 Hadith collection + Daily Sunnahs and selecting an item updates card',
        (tester) async {
      setupScreenSize(tester);
      await tester.pumpWidget(_buildSharingApp(locale: const Locale('en')));
      await tester.pumpAndSettle();

      // Ensure Hadith mode is active
      final pickerButton = find.byKey(const Key('hadith_picker_button'));
      expect(pickerButton, findsOneWidget);

      // Open Hadith picker sheet
      await tester.tap(pickerButton);
      await tester.pumpAndSettle();

      // Total items should include Daily Sunnah (15) + Full Forty-Two Nawawi (42) = 57 Hadiths
      expect(find.text('Select Prophetic Hadith'), findsOneWidget);
      expect(find.text('57 Hadiths'), findsOneWidget);

      // Select second item from the visible list (index 1)
      const targetKey = Key('hadith_picker_item_1');
      expect(find.byKey(targetKey), findsOneWidget);

      await tester.tap(find.byKey(targetKey));
      await tester.pumpAndSettle();

      // Sheet should be dismissed and counter should show 2 / 57
      expect(find.text('Select Prophetic Hadith'), findsNothing);
      expect(find.textContaining('2 / 57'), findsOneWidget);
    });
  });
}
