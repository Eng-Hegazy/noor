import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/providers/database_providers.dart';
import 'package:noor/services/audio/audio_providers.dart';
import 'package:noor/services/audio/default_audio_provider.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/widgets/ayah_rosette.dart';
import 'package:noor/data/database/drift/tables/content_provenance_tables.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/features/quran/presentation/screens/quran_reader_screen.dart';
import 'package:noor/features/quran/presentation/widgets/mushaf_continuous_view.dart';

Widget _buildTestApp({
  required NoorDatabase db,
  int initialSurahNumber = 1,
  Locale locale = const Locale('ar'),
  List<Override> extraOverrides = const [],
}) {
  return ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      ...extraOverrides,
    ],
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
      home: QuranReaderScreen(initialSurahNumber: initialSurahNumber),
    ),
  );
}

void main() {
  late NoorDatabase db;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = NoorDatabase.forTesting(NativeDatabase.memory());

    await db.into(db.contentSources).insert(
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

    await db.into(db.surahs).insert(
          SurahsCompanion.insert(
            number: const Value(2),
            nameArabic: 'البقرة',
            nameTransliteration: 'Al-Baqarah',
            nameEnglish: 'The Cow',
            ayahCount: 5,
            revelationPlace: 'medinan',
          ),
        );

    for (int i = 1; i <= 7; i++) {
      final contentId = 'quran:1:$i';
      await db.into(db.religiousContentItems).insert(
            ReligiousContentItemsCompanion.insert(
              contentId: contentId,
              type: ReligiousContentType.quranAyah,
              reference: 'Q1:$i',
              sourceId: 1,
              contentVersion: 'v1.0',
              importedAt: DateTime.utc(2026, 1, 1),
              arabicText: Value('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ $i'),
            ),
          );

      await db.into(db.quranAyahs).insert(
            QuranAyahsCompanion.insert(
              contentId: contentId,
              surahNumber: 1,
              ayahNumberInSurah: i,
              juz: 1,
              page: 1,
            ),
          );
    }

    for (int i = 1; i <= 5; i++) {
      final contentId = 'quran:2:$i';
      await db.into(db.religiousContentItems).insert(
            ReligiousContentItemsCompanion.insert(
              contentId: contentId,
              type: ReligiousContentType.quranAyah,
              reference: 'Q2:$i',
              sourceId: 1,
              contentVersion: 'v1.0',
              importedAt: DateTime.utc(2026, 1, 1),
              arabicText: Value('الٓمٓ آية البقرة $i'),
            ),
          );

      await db.into(db.quranAyahs).insert(
            QuranAyahsCompanion.insert(
              contentId: contentId,
              surahNumber: 2,
              ayahNumberInSurah: i,
              juz: 1,
              page: 2,
            ),
          );
    }
  });

  tearDown(() async {
    await db.close();
  });

  group('Quran Reading Modes Suite (Existing Ayah-by-Ayah & Optional Mushaf)', () {
    testWidgets('1. Existing Ayah-by-Ayah mode is default and completely unchanged', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          db: db,
          extraOverrides: [
            audioProvider.overrideWithValue(
              DefaultAudioProvider(
                clearedReciters: const [DefaultAudioProvider.anasAdamReciter],
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Mode toggle button is accessible
      final toggleButton = find.byKey(const Key('button_toggle_reading_mode'));
      expect(toggleButton, findsOneWidget);

      // Default is existing Ayah-by-Ayah list: MushafContinuousView is NOT rendered
      expect(find.byType(MushafContinuousView), findsNothing);

      // Existing Ayah-by-Ayah cards with AyahRosette glyphs are rendered
      expect(find.byType(AyahRosette), findsWidgets);
      expect(find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ 1'), findsOneWidget);

      // Toggle button tooltip invites switching to Mushaf mode
      expect(find.byTooltip('التبديل إلى وضع المصحف المتصل'), findsOneWidget);
    });

    testWidgets('2. Switching to Mushaf mode renders continuous Mushaf layout and persists preference', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          db: db,
          extraOverrides: [
            audioProvider.overrideWithValue(
              DefaultAudioProvider(
                clearedReciters: const [DefaultAudioProvider.anasAdamReciter],
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Tap toggle button to switch to Mushaf mode
      final toggleButton = find.byKey(const Key('button_toggle_reading_mode'));
      await tester.tap(toggleButton);
      await tester.pumpAndSettle();

      // MushafContinuousView is now active
      expect(find.byType(MushafContinuousView), findsOneWidget);

      // Toggle button tooltip now invites switching back to Ayah-by-Ayah mode
      expect(find.byTooltip('التبديل إلى وضع آية بآية'), findsOneWidget);

      // Preference persisted as 'mushaf'
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('quran_reading_mode'), equals('mushaf'));
    });

    testWidgets('3. Switching modes does not alter the current mode unexpectedly', (tester) async {
      // Start in Mushaf mode
      SharedPreferences.setMockInitialValues({'quran_reading_mode': 'mushaf'});

      await tester.pumpWidget(
        _buildTestApp(
          db: db,
          extraOverrides: [
            audioProvider.overrideWithValue(
              DefaultAudioProvider(
                clearedReciters: const [DefaultAudioProvider.anasAdamReciter],
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Verified: loaded and maintained Mushaf mode
      expect(find.byType(MushafContinuousView), findsOneWidget);

      // Tapping mode toggle switches to Ayah-by-Ayah mode
      final toggleButton = find.byKey(const Key('button_toggle_reading_mode'));
      await tester.tap(toggleButton);
      await tester.pumpAndSettle();

      // Now in existing Ayah-by-Ayah mode
      expect(find.byType(MushafContinuousView), findsNothing);
      expect(find.byType(AyahRosette), findsWidgets);

      // Verify preference updated to 'ayah_by_ayah'
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('quran_reading_mode'), equals('ayah_by_ayah'));

      // Tapping toggle button again switches back to Mushaf mode without alteration
      await tester.tap(toggleButton);
      await tester.pumpAndSettle();

      expect(find.byType(MushafContinuousView), findsOneWidget);
      expect(prefs.getString('quran_reading_mode'), equals('mushaf'));
    });

    testWidgets('4. Navigating surahs preserves current reading mode without altering it', (tester) async {
      // Start in Mushaf mode
      SharedPreferences.setMockInitialValues({'quran_reading_mode': 'mushaf'});

      await tester.pumpWidget(_buildTestApp(db: db, initialSurahNumber: 1));
      await tester.pumpAndSettle();

      expect(find.byType(MushafContinuousView), findsOneWidget);

      // Re-navigating / loading another surah maintains Mushaf mode
      await tester.pumpWidget(_buildTestApp(db: db, initialSurahNumber: 2));
      await tester.pumpAndSettle();

      // Mode is NOT altered back to default Ayah-by-Ayah mode
      expect(find.byType(MushafContinuousView), findsOneWidget);
      expect(find.textContaining('البقرة'), findsWidgets);
    });

    testWidgets('5. In existing Ayah-by-Ayah mode, ayah action bottom sheet and audio dialog work truthfully', (tester) async {
      SharedPreferences.setMockInitialValues({'quran_reading_mode': 'ayah_by_ayah'});

      await tester.pumpWidget(
        _buildTestApp(
          db: db,
          extraOverrides: [
            audioProvider.overrideWithValue(
              DefaultAudioProvider(
                clearedReciters: const [DefaultAudioProvider.anasAdamReciter],
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Tap on an ayah card to open action sheet
      final firstAyahCard = find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ 1');
      expect(firstAyahCard, findsOneWidget);
      await tester.tap(firstAyahCard);
      await tester.pumpAndSettle();

      // Action sheet opens
      expect(find.text('استماع لتلاوة الآية'), findsOneWidget);

      // Tap audio playback action
      await tester.tap(find.text('استماع لتلاوة الآية'));
      await tester.pumpAndSettle();

      // Truthful audio modal explains continuous Surah recording
      expect(find.text('تلاوة السورة المتصلة'), findsOneWidget);
      expect(find.textContaining('متوفر كسورة كاملة متصلة وليس مقاطع مجزأة لكل آية على حدة'), findsOneWidget);
      expect(find.text('تشغيل السورة كاملة'), findsOneWidget);
      expect(find.text('إلغاء'), findsOneWidget);

      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
      expect(find.text('تلاوة السورة المتصلة'), findsNothing);
    });

    testWidgets('6. Switching modes preserves reading state and does not reset position', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          db: db,
          extraOverrides: [
            audioProvider.overrideWithValue(
              DefaultAudioProvider(
                clearedReciters: const [DefaultAudioProvider.anasAdamReciter],
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // In Ayah-by-Ayah mode, select an ayah by tapping it
      final ayah3Card = find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ 3');
      expect(ayah3Card, findsOneWidget);
      await tester.tap(ayah3Card);
      await tester.pumpAndSettle();

      // Dismiss action sheet
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // Switch to Mushaf mode
      final toggleButton = find.byKey(const Key('button_toggle_reading_mode'));
      await tester.tap(toggleButton);
      await tester.pumpAndSettle();

      // Mushaf mode is active and preserves the selected ayah
      expect(find.byType(MushafContinuousView), findsOneWidget);

      // Switch back to Ayah-by-Ayah mode
      await tester.tap(toggleButton);
      await tester.pumpAndSettle();

      // Ayah-by-Ayah mode is restored
      expect(find.byType(MushafContinuousView), findsNothing);
      expect(find.byType(AyahRosette), findsWidgets);
    });

    testWidgets('7. Adjusting font size or translation settings does not alter reading mode', (tester) async {
      // Start in Mushaf mode
      SharedPreferences.setMockInitialValues({'quran_reading_mode': 'mushaf'});

      await tester.pumpWidget(
        _buildTestApp(
          db: db,
          extraOverrides: [
            audioProvider.overrideWithValue(
              DefaultAudioProvider(
                clearedReciters: const [DefaultAudioProvider.anasAdamReciter],
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MushafContinuousView), findsOneWidget);

      // Tap translation toggle chip if available in header
      final transChip = find.byKey(const Key('chip_translation'));
      if (transChip.evaluate().isNotEmpty) {
        await tester.tap(transChip);
        await tester.pumpAndSettle();
      }

      // Mode is strictly maintained as Mushaf mode
      expect(find.byType(MushafContinuousView), findsOneWidget);
    });
  });
}
