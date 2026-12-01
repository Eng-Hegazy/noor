import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/data/repositories/hadeethenc_supplications_repository.dart';
import 'package:noor/features/adhkar/presentation/screens/adhkar_home_screen.dart';
import 'package:noor/features/calendar/presentation/screens/calendar_home_screen.dart';
import 'package:noor/features/hadith/presentation/screens/hadith_home_screen.dart';
import 'package:noor/features/tasbeeh/presentation/screens/tasbeeh_home_screen.dart';

Widget _buildTestApp(Widget home, {Locale locale = const Locale('en'), List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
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
      home: home,
    ),
  );
}

void main() {
  group('Remembrance Feature Suite', () {
    testWidgets('AdhkarHomeScreen renders categories and increments dhikr counter', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildTestApp(const AdhkarHomeScreen()));
      await tester.pumpAndSettle();

      // Quick links
      expect(find.text('Tasbeeh'), findsOneWidget);
      expect(find.text('Hadith'), findsOneWidget);
      expect(find.text('Calendar'), findsOneWidget);

      // Morning & Post-Prayer sections
      expect(find.text('Morning Adhkar'), findsOneWidget);
      expect(find.text('After Prayer Adhkar'), findsOneWidget);

      // Increment counter
      final counter = find.text('0 / 1').first;
      expect(counter, findsOneWidget);

      await tester.tap(counter);
      await tester.pumpAndSettle();

      expect(find.text('1 / 1'), findsOneWidget);
    });

    testWidgets('AdhkarHomeScreen category filtering updates visible sections dynamically', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildTestApp(const AdhkarHomeScreen()));
      await tester.pumpAndSettle();

      // Initially All is selected: both Morning and After Prayer headers are present
      expect(find.text('Morning Adhkar'), findsOneWidget);
      expect(find.text('After Prayer Adhkar'), findsOneWidget);

      // Select 'Morning' filter
      await tester.tap(find.widgetWithText(ChoiceChip, 'Morning'));
      await tester.pumpAndSettle();

      expect(find.text('Morning Adhkar'), findsOneWidget);
      expect(find.text('After Prayer Adhkar'), findsNothing);
      expect(find.text('Evening Adhkar'), findsNothing);

      // Select 'After Prayer' filter
      await tester.tap(find.widgetWithText(ChoiceChip, 'After Prayer'));
      await tester.pumpAndSettle();

      expect(find.text('Morning Adhkar'), findsNothing);
      expect(find.text('After Prayer Adhkar'), findsOneWidget);
      expect(find.text('Evening Adhkar'), findsNothing);

      // Switch back to 'All Adhkar'
      await tester.tap(find.widgetWithText(ChoiceChip, 'All Adhkar'));
      await tester.pumpAndSettle();

      expect(find.text('Morning Adhkar'), findsOneWidget);
      expect(find.text('After Prayer Adhkar'), findsOneWidget);
    });

    testWidgets('AdhkarHomeScreen renders licensing status banner and displays 100% verified HadeethEnc licensing', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildTestApp(const AdhkarHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Daily Adhkar & Supplications (Verified Matn & Translations)'), findsOneWidget);
      expect(find.textContaining('All translations and commentaries are officially licensed and verified from Rowwad Translation Center (HadeethEnc.com)'), findsWidgets);
    });

    testWidgets('AdhkarHomeScreen renders HadeethEnc verified supplications section with complete attribution', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final preloadedRepo = HadeethEncSupplicationsRepository();
      final file = File('assets/database/hadeethenc_supplications_snapshot.json');
      await preloadedRepo.initialize(file.readAsStringSync());

      await tester.pumpWidget(
        _buildTestApp(
          const AdhkarHomeScreen(),
          overrides: [
            hadeethEncSupplicationsRepositoryProvider.overrideWithValue(preloadedRepo),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Verified HadeethEnc chip is present
      final chipFinder = find.widgetWithText(ChoiceChip, 'Verified (HadeethEnc)');
      expect(chipFinder, findsOneWidget);

      // Scroll to and select 'Verified (HadeethEnc)' category chip
      await tester.ensureVisible(chipFinder);
      await tester.tap(chipFinder);
      await tester.pumpAndSettle();

      // Core 28 Hisn al-Muslim headers are hidden
      expect(find.text('Morning Adhkar'), findsNothing);
      expect(find.text('After Prayer Adhkar'), findsNothing);

      // Verified supplications header and banner are visible
      expect(find.text('Verified Supplications (HadeethEnc)'), findsOneWidget);
      expect(find.textContaining('Rowwad Translation Center (v1.0.0)'), findsOneWidget);
      expect(find.textContaining('info@hadeethenc.com'), findsWidgets);

      // Buttons to view full transcript & commentary exist
      final detailBtns = find.text('View Full Transcript & Commentary');
      expect(detailBtns, findsWidgets);

      // Tap first visible button to open HadeethEncDetailSheet
      final firstDetailBtn = detailBtns.first;
      await tester.ensureVisible(firstDetailBtn);
      await tester.tap(firstDetailBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Full transcript sheet opened with Condition 4 retained fields
      expect(find.textContaining('HadeethEnc.com'), findsWidgets);
      expect(find.textContaining('Rowwad Translation Center'), findsWidgets);
      expect(find.text('Scholarly Commentary (Sharh)'), findsOneWidget);
      expect(find.textContaining('info@hadeethenc.com'), findsWidgets);
    });

    testWidgets('AdhkarHomeScreen renders exact HadeethEnc translation and badge in English mode', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final preloadedRepo = HadeethEncSupplicationsRepository();
      final file = File('assets/database/hadeethenc_supplications_snapshot.json');
      await preloadedRepo.initialize(file.readAsStringSync());

      await tester.pumpWidget(
        _buildTestApp(
          const AdhkarHomeScreen(),
          overrides: [
            hadeethEncSupplicationsRepositoryProvider.overrideWithValue(preloadedRepo),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Morning item m2 (Sayyid al-Istighfar, exact match) has licensed translation
      final sayyidTranslation = find.textContaining('O Allah, You are my Lord. You created me');
      expect(sayyidTranslation, findsOneWidget);

      // Attribution badge exists
      final badge = find.byKey(const ValueKey('dhikr_hadeethenc_badge_m2'));
      expect(badge, findsOneWidget);

      // Tapping badge opens HadeethEncDetailSheet
      await tester.ensureVisible(badge);
      await tester.tap(badge);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Sheet is displayed with takhrij and commentary
      expect(find.text('Scholarly Commentary (Sharh)'), findsOneWidget);
      expect(find.textContaining('Sayyid al-Istighfar'), findsWidgets);
    });

    testWidgets('AdhkarHomeScreen in Arabic mode renders commentary button for exact matches', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final preloadedRepo = HadeethEncSupplicationsRepository();
      final file = File('assets/database/hadeethenc_supplications_snapshot.json');
      await preloadedRepo.initialize(file.readAsStringSync());

      await tester.pumpWidget(
        _buildTestApp(
          const AdhkarHomeScreen(),
          locale: const Locale('ar'),
          overrides: [
            hadeethEncSupplicationsRepositoryProvider.overrideWithValue(preloadedRepo),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Commentary button exists next to attribution for m2
      final commentaryBtn = find.byKey(const ValueKey('dhikr_commentary_btn_m2'));
      expect(commentaryBtn, findsOneWidget);

      await tester.ensureVisible(commentaryBtn);
      await tester.tap(commentaryBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('الشرح المعتمد'), findsOneWidget);
      expect(find.textContaining('أَنْتَ رَبِّي'), findsWidgets);
    });

    testWidgets('TasbeehHomeScreen increments count and changes presets', (tester) async {
      await tester.pumpWidget(_buildTestApp(const TasbeehHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);
      expect(find.text('SubhanAllah'), findsOneWidget);

      // Tap to increment
      await tester.tap(find.text('0'));
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);

      // Switch preset to Alhamdulillah
      await tester.tap(find.text('Alhamdulillah'));
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);
      expect(find.textContaining('Alhamdulillah • Target: 33'), findsOneWidget);
    });

    testWidgets('AdhkarHomeScreen renders 100% verified HadeethEnc translations across entries with zero withheld translations', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final preloadedRepo = HadeethEncSupplicationsRepository();
      final file = File('assets/database/hadeethenc_supplications_snapshot.json');
      await preloadedRepo.initialize(file.readAsStringSync());

      await tester.pumpWidget(
        _buildTestApp(
          const AdhkarHomeScreen(),
          overrides: [
            hadeethEncSupplicationsRepositoryProvider.overrideWithValue(preloadedRepo),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Verified replacements render their official English translations
      expect(find.textContaining('Al-Mu\'awwidhatān'), findsWidgets); // m1 replacement
      expect(find.textContaining('To say "Glory be to Allah, praise be to Allah'), findsWidgets); // m7 replacement

      // No withheld translation warning banners exist
      expect(find.text('English translation pending formal licensing clearance'), findsNothing);
    });

    testWidgets('TasbeehHomeScreen generous touch area increments and reset dialog clears count', (tester) async {
      await tester.pumpWidget(_buildTestApp(const TasbeehHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);

      // Tap on the "Tap anywhere" prompt within the central expanded area
      await tester.tap(find.text('Tap anywhere'));
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);

      // Tap reset button to open confirmation dialog
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();

      expect(find.text('Reset Counter?'), findsOneWidget);

      // Confirm reset
      await tester.tap(find.widgetWithText(TextButton, 'Reset'));
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('HadithHomeScreen renders 40 Hadith items with attribution', (tester) async {
      await tester.pumpWidget(_buildTestApp(const HadithHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Hadith 1'), findsOneWidget);
      expect(find.text('Actions are by intentions'), findsOneWidget);
      expect(find.text('Sahih al-Bukhari 1, Sahih Muslim 1907'), findsOneWidget);
    });

    testWidgets('CalendarHomeScreen renders offline Hijri date and sacred occasions', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildTestApp(const CalendarHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.textContaining('AH'), findsWidgets);
      expect(find.text('Day of Ashura'), findsOneWidget);
      expect(find.text('Eid al-Fitr'), findsOneWidget);
      expect(find.text('Day of Arafah (Fasting for non-pilgrims)'), findsOneWidget);
    });
  });
}
