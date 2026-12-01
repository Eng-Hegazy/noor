import 'package:drift/drift.dart';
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
import 'package:noor/data/database/drift/tables/content_provenance_tables.dart';
import 'package:noor/features/quran/presentation/screens/quran_home_screen.dart';
import 'package:noor/features/quran/presentation/screens/quran_reader_screen.dart';

Widget _buildQuranTestApp({
  required NoorDatabase db,
  Widget? home,
}) {
  return ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: home ?? const QuranHomeScreen(),
    ),
  );
}

void main() {
  late NoorDatabase db;

  setUp(() async {
    db = NoorDatabase.forTesting(NativeDatabase.memory());

    // Seed test data
    final sourceId = await db.into(db.contentSources).insert(
          ContentSourcesCompanion.insert(
            name: 'Tanzil Project',
            sourceUrl: 'https://tanzil.net',
            license: 'CC BY 3.0',
            attributionText: 'Arabic text: Tanzil Project (tanzil.net)',
            licenseDocUrl: 'https://tanzil.net/docs/text_license',
          ),
        );

    await db.into(db.surahs).insert(
          SurahsCompanion.insert(
            number: const Value(1),
            nameArabic: 'الفاتحة',
            nameTransliteration: 'Al-Fatihah',
            nameEnglish: 'The Opening',
            ayahCount: 7,
            revelationPlace: 'meccan',
          ),
        );

    await db.into(db.religiousContentItems).insert(
          ReligiousContentItemsCompanion.insert(
            contentId: 'quran:1:1',
            type: ReligiousContentType.quranAyah,
            reference: 'Q1:1',
            arabicText: const Value('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'),
            sourceId: sourceId,
            contentVersion: 'v1.0',
            importedAt: DateTime.utc(2026, 1, 1),
            verificationStatus: const Value(VerificationStatus.verified),
          ),
        );

    await db.into(db.quranAyahs).insert(
          QuranAyahsCompanion.insert(
            contentId: 'quran:1:1',
            surahNumber: 1,
            ayahNumberInSurah: 1,
            juz: 1,
            page: 1,
          ),
        );
  });

  tearDown(() async {
    await db.close();
  });

  group('QuranHomeScreen', () {
    testWidgets('renders search bar, tabs, and seeded surahs', (tester) async {
      await tester.pumpWidget(_buildQuranTestApp(db: db));
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Surah'), findsOneWidget);
      expect(find.text('Juz'), findsOneWidget);
      expect(find.text('Bookmarks'), findsOneWidget);

      expect(find.text('Al-Fatihah'), findsOneWidget);
      expect(find.text('The Opening • 7 verses'), findsOneWidget);
    });

    testWidgets('filters surahs when typing in search bar', (tester) async {
      await tester.pumpWidget(_buildQuranTestApp(db: db));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Fatihah');
      await tester.pumpAndSettle();
      expect(find.text('Al-Fatihah'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'NonExistentSurah');
      await tester.pumpAndSettle();
      expect(find.text('No Surahs found'), findsOneWidget);
    });

    testWidgets('switches to Juz tab and displays 30 Juz cards', (tester) async {
      await tester.pumpWidget(_buildQuranTestApp(db: db));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Juz'));
      await tester.pumpAndSettle();

      expect(find.text('Juz 1'), findsOneWidget);
      expect(find.text('Juz 2'), findsOneWidget);
    });

    testWidgets('switches to Bookmarks tab and displays empty state message', (tester) async {
      await tester.pumpWidget(_buildQuranTestApp(db: db));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bookmarks'));
      await tester.pumpAndSettle();

      expect(find.text('No verses bookmarked yet.'), findsOneWidget);
    });
  });

  group('QuranReaderScreen', () {
    testWidgets('renders surah header, ayah text, and AyahRosette', (tester) async {
      await tester.pumpWidget(
        _buildQuranTestApp(
          db: db,
          home: const QuranReaderScreen(initialSurahNumber: 1),
        ),
      );
      await tester.pumpAndSettle();

      // Surah Al-Fatihah header
      expect(find.text('سُورَةُ الفاتحة'), findsOneWidget);
      expect(find.text('The Opening • 7 Verses • MECCAN'), findsOneWidget);

      // Ayah rosette and verse text
      expect(find.byType(AyahRosette), findsWidgets);
      expect(find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'), findsOneWidget);
    });

    testWidgets('toggles transliteration display when transliteration chip is tapped', (tester) async {
      await tester.pumpWidget(
        _buildQuranTestApp(
          db: db,
          home: const QuranReaderScreen(initialSurahNumber: 1),
        ),
      );
      await tester.pumpAndSettle();

      // Transliteration should initially not be visible
      expect(find.textContaining('Bismil-lāhir-Raḥmānir-Raḥīm'), findsNothing);

      // Verify the mode chips exist
      expect(find.byKey(const Key('chip_arabic')), findsOneWidget);
      expect(find.byKey(const Key('chip_translation')), findsOneWidget);
      expect(find.byKey(const Key('chip_transliteration')), findsOneWidget);

      // Tap transliteration chip to toggle ON
      await tester.tap(find.byKey(const Key('chip_transliteration')));
      await tester.pumpAndSettle();

      // Transliteration text should now be visible beneath the verse
      expect(find.textContaining('Bismil-lāhir-Raḥmānir-Raḥīm'), findsOneWidget);
      expect(find.text('Phonetic'), findsOneWidget);

      // Tap transliteration chip again to toggle OFF
      await tester.tap(find.byKey(const Key('chip_transliteration')));
      await tester.pumpAndSettle();

      // Transliteration text should be hidden
      expect(find.textContaining('Bismil-lāhir-Raḥmānir-Raḥīm'), findsNothing);
    });

    testWidgets('Memorization Mode masks verses, reveals on tap, and allows re-hiding', (tester) async {
      await tester.pumpWidget(
        _buildQuranTestApp(
          db: db,
          home: const QuranReaderScreen(initialSurahNumber: 1),
        ),
      );
      await tester.pumpAndSettle();

      // Initially verse text is directly visible
      expect(find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'), findsOneWidget);
      expect(find.textContaining('hidden'), findsNothing);

      // Find and tap the Memorization Mode toggle in AppBar
      final hifzButton = find.byTooltip('Memorization Mode');
      expect(hifzButton, findsOneWidget);
      await tester.tap(hifzButton);
      await tester.pumpAndSettle();

      // Verse text is now masked!
      expect(find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'), findsNothing);
      expect(find.textContaining('Ayah 1 hidden'), findsOneWidget);

      // Tap the masked box to reveal the Ayah
      await tester.tap(find.textContaining('Ayah 1 hidden'));
      await tester.pumpAndSettle();

      // Now the verse is revealed and "Hide again" button is shown
      expect(find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'), findsOneWidget);
      expect(find.text('Hide again'), findsOneWidget);

      // Tap "Hide again"
      await tester.tap(find.text('Hide again'));
      await tester.pumpAndSettle();

      // It is masked again
      expect(find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'), findsNothing);
      expect(find.textContaining('Ayah 1 hidden'), findsOneWidget);

      // Toggle off Memorization Mode
      await tester.tap(hifzButton);
      await tester.pumpAndSettle();

      // Verse is back to normal display
      expect(find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'), findsOneWidget);
    });
  });
}
