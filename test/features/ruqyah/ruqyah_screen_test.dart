import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/data/models/ruqyah_item.dart';
import 'package:noor/data/repositories/ruqyah_repository.dart';
import 'package:noor/features/ruqyah/presentation/screens/ruqyah_home_screen.dart';
import 'package:noor/features/ruqyah/presentation/widgets/ruqyah_card.dart';

Widget _buildRuqyahTestApp({Locale locale = const Locale('ar')}) {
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
      home: const RuqyahHomeScreen(),
    ),
  );
}

void main() {
  group('Ruqyah Repository Integrity Tests', () {
    const repo = RuqyahRepository();

    test('Contains verified items with non-empty primary sources', () {
      final items = repo.getItemsByCategory(RuqyahCategory.all);
      expect(items.length, greaterThanOrEqualTo(10));

      for (final item in items) {
        expect(item.id.isNotEmpty, isTrue);
        expect(item.titleArabic.isNotEmpty, isTrue);
        expect(item.titleEnglish.isNotEmpty, isTrue);
        expect(item.arabicText.isNotEmpty, isTrue);
        expect(item.englishTranslation.isNotEmpty, isTrue);
        expect(item.sourceReference.isNotEmpty, isTrue);
        expect(item.sourceAttribution.isNotEmpty, isTrue);
        expect(item.recommendedRepetitions, greaterThan(0));

        // Must cite canonical primary sources
        final ref = item.sourceReference.toLowerCase();
        expect(
          ref.contains('sahih') || ref.contains('surah') || ref.contains('hadeethenc'),
          isTrue,
        );
      }
    });

    test('Filtering by category correctly partitions Quran vs Sunnah items', () {
      final quranItems = repo.getItemsByCategory(RuqyahCategory.quran);
      final sunnahItems = repo.getItemsByCategory(RuqyahCategory.sunnah);
      final allItems = repo.getItemsByCategory(RuqyahCategory.all);

      expect(quranItems.isNotEmpty, isTrue);
      expect(sunnahItems.isNotEmpty, isTrue);
      expect(quranItems.length + sunnahItems.length, equals(allItems.length));

      for (final item in quranItems) {
        expect(item.category, equals(RuqyahCategory.quran));
      }
      for (final item in sunnahItems) {
        expect(item.category, equals(RuqyahCategory.sunnah));
      }
    });

    test('Quran and Sunnah Ruqyah audio playback configurations are exact', () {
      final allItems = repo.getItemsByCategory(RuqyahCategory.all);

      // Ayat Al-Kursi must play verse 255 only
      final kursi = allItems.firstWhere((i) => i.id == 'ruqyah_kursi');
      expect(kursi.surahNumber, equals(2));
      expect(kursi.startAyah, equals(255));
      expect(kursi.endAyah, equals(255));
      expect(kursi.hasAudio, isTrue);

      // Khawatim Al-Baqarah must play verses 285-286 only
      final baqarahLast2 = allItems.firstWhere((i) => i.id == 'ruqyah_baqarah_last2');
      expect(baqarahLast2.surahNumber, equals(2));
      expect(baqarahLast2.startAyah, equals(285));
      expect(baqarahLast2.endAyah, equals(286));
      expect(baqarahLast2.hasAudio, isTrue);

      // Sunnah items do not have audio configured
      final sunnahItems = repo.getItemsByCategory(RuqyahCategory.sunnah);
      for (final item in sunnahItems) {
        expect(item.hasAudio, isFalse);
        expect(item.audioAssetPath, isNull);
      }
    });
  });

  group('RuqyahHomeScreen Widget Tests', () {
    testWidgets('Renders AppBar, theological disclaimer, and items', (tester) async {
      await tester.pumpWidget(_buildRuqyahTestApp());
      await tester.pumpAndSettle();

      expect(find.text('الرقية الشرعية المطهرة'), findsOneWidget);
      expect(find.text('تنبيه شرعي وطبي'), findsOneWidget);
      expect(find.byType(RuqyahCard), findsWidgets);
    });

    testWidgets('Category filtering updates displayed cards', (tester) async {
      await tester.pumpWidget(_buildRuqyahTestApp());
      await tester.pumpAndSettle();

      // Tap 'من السنة'
      final sunnahChip = find.text('الأدعية النبوية');
      expect(sunnahChip, findsOneWidget);
      await tester.tap(sunnahChip);
      await tester.pumpAndSettle();

      // Should display Prophetic Duas
      expect(find.text('دعاء الشفاء وكشف البأس'), findsOneWidget);
      expect(find.text('سورة الفاتحة (أم الكتاب والشافية)'), findsNothing);

      // Tap 'آيات القرآن الكريم'
      final quranChip = find.text('آيات القرآن الكريم');
      expect(quranChip, findsOneWidget);
      await tester.tap(quranChip);
      await tester.pumpAndSettle();

      // Should display Quranic Ruqyah
      expect(find.text('سورة الفاتحة (أم الكتاب والشافية)'), findsOneWidget);
      expect(find.text('دعاء الشفاء وكشف البأس'), findsNothing);
    });

    testWidgets('Search query filters Ruqyah items dynamically', (tester) async {
      await tester.pumpWidget(_buildRuqyahTestApp());
      await tester.pumpAndSettle();

      final searchField = find.byType(TextField);
      expect(searchField, findsOneWidget);

      await tester.enterText(searchField, 'الفلق');
      await tester.pumpAndSettle();

      expect(find.text('سورة الفلق (المعوذتان)'), findsOneWidget);
      expect(find.text('سورة الفاتحة (أم الكتاب والشافية)'), findsNothing);
    });

    testWidgets('Tapping RuqyahCard increments repetition counter and resets', (tester) async {
      await tester.pumpWidget(_buildRuqyahTestApp());
      await tester.pumpAndSettle();

      final counterPill = find.text('0 / 7');
      await tester.ensureVisible(counterPill);
      await tester.pumpAndSettle();

      // Tap the card to increment
      await tester.tap(counterPill);
      await tester.pumpAndSettle();

      expect(find.text('1 / 7'), findsOneWidget);

      // Tap the reset button
      final resetButton = find.byIcon(Icons.refresh);
      await tester.ensureVisible(resetButton);
      await tester.pumpAndSettle();
      await tester.tap(resetButton);
      await tester.pumpAndSettle();

      expect(find.text('0 / 7'), findsOneWidget);
    });

    testWidgets('Tapping completed Ruqyah item toggles/unchecks it back to 0', (tester) async {
      await tester.pumpWidget(_buildRuqyahTestApp());
      await tester.pumpAndSettle();

      final firstCard = find.byType(RuqyahCard).first;
      await tester.ensureVisible(firstCard);
      await tester.pumpAndSettle();

      // Tap 7 times to reach completion (7 / 7)
      for (int i = 0; i < 7; i++) {
        await tester.tap(firstCard);
        await tester.pumpAndSettle();
      }
      expect(find.text('7 / 7'), findsOneWidget);

      // Tap again to uncheck/undo back to 0
      await tester.tap(firstCard);
      await tester.pumpAndSettle();
      expect(find.text('0 / 7'), findsOneWidget);
    });

    testWidgets('Restart session resets all counters when confirmed', (tester) async {
      await tester.pumpWidget(_buildRuqyahTestApp());
      await tester.pumpAndSettle();

      final firstCard = find.byType(RuqyahCard).first;
      await tester.ensureVisible(firstCard);
      await tester.pumpAndSettle();

      // Tap once to increment
      await tester.tap(firstCard);
      await tester.pumpAndSettle();
      expect(find.text('1 / 7'), findsOneWidget);

      // Tap restart button in AppBar
      final restartBtn = find.byIcon(Icons.restart_alt_rounded);
      expect(restartBtn, findsOneWidget);
      await tester.tap(restartBtn);
      await tester.pumpAndSettle();

      // Confirm dialog shows up
      expect(find.text('إعادة بدء جلسة الرقية'), findsOneWidget);
      final confirmBtn = find.text('نعم، أعد البدء');
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      // Verify reset back to 0 / 7
      expect(find.text('0 / 7'), findsOneWidget);
    });
  });
}
