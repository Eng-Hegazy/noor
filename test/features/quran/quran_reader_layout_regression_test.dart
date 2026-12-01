import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/providers/database_providers.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/database/drift/tables/content_provenance_tables.dart';
import 'package:noor/features/quran/presentation/screens/quran_reader_screen.dart';

Widget _buildReaderTestApp({
  required NoorDatabase db,
  Widget? home,
  Locale locale = const Locale('ar'),
}) {
  return ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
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
      home: home ?? const QuranReaderScreen(initialSurahNumber: 1),
    ),
  );
}

void main() {
  late NoorDatabase db;

  setUp(() async {
    db = NoorDatabase.forTesting(NativeDatabase.memory());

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

  group('QuranReaderScreen Layout Regression Suite', () {
    testWidgets('Reader AppBar renders without overflow and all controls are accessible on narrow width (320px)', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildReaderTestApp(db: db));
      await tester.pumpAndSettle();

      // No overflow in AppBar
      expect(tester.takeException(), isNull);

      // Verify primary actions are present and clickable
      final searchButton = find.byIcon(Icons.search);
      expect(searchButton, findsOneWidget);

      final hifzButton = find.byTooltip('وضع الحفظ والتسميع');
      expect(hifzButton, findsOneWidget);

      final focusButton = find.byIcon(Icons.fullscreen);
      expect(focusButton, findsOneWidget);

      final moreMenuButton = find.byIcon(Icons.more_vert);
      expect(moreMenuButton, findsOneWidget);

      // Tap more options menu to verify overflow items
      await tester.tap(moreMenuButton);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('تعديل حجم الخط'), findsOneWidget);
      expect(find.text('الانتقال لرقم الصفحة'), findsOneWidget);
      expect(find.text('اختيار القارئ'), findsOneWidget);
      expect(find.text('القرّاء والتنزيلات'), findsOneWidget);

      // Close menu
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
    });

    testWidgets('Ayah Action Sheet renders without overflow and scrolls on short available height (400px)', (tester) async {
      tester.view.physicalSize = const Size(360, 400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildReaderTestApp(db: db));
      await tester.pumpAndSettle();

      // Scroll until Ayah is visible on short viewport
      await tester.scrollUntilVisible(
        find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'),
        50,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      // Tap on the Ayah to open Ayah actions bottom sheet
      await tester.tap(find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'));
      await tester.pumpAndSettle();

      // Ensure no layout overflow exception
      expect(tester.takeException(), isNull);

      // Verify top items are visible
      expect(find.text('استماع لتلاوة الآية'), findsOneWidget);
      expect(find.text('تعلّم النطق والتجويد (تكرار الآية)'), findsOneWidget);

      // Scroll to the bottom of the action sheet
      await tester.drag(find.text('استماع لتلاوة الآية'), const Offset(0, -300));
      await tester.pumpAndSettle();

      // Verify bottom items are reachable through scrolling without overflow
      expect(find.text('تصميم بطاقة مشاركة للآية'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tajweed Repetition & Speed controls wrap responsively without overflow on narrow width', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildReaderTestApp(db: db));
      await tester.pumpAndSettle();

      // Open Ayah action sheet
      await tester.tap(find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'));
      await tester.pumpAndSettle();

      // Tap "Learn Pronunciation & Practice"
      await tester.tap(find.text('تعلّم النطق والتجويد (تكرار الآية)'));
      await tester.pumpAndSettle();

      // Verify no overflow in pronunciation modal
      expect(tester.takeException(), isNull);

      // Verify all repetition chips are present and interactive
      expect(find.text('التكرار: '), findsOneWidget);
      expect(find.text('1x'), findsOneWidget);
      expect(find.text('3x'), findsOneWidget);
      expect(find.text('5x'), findsOneWidget);
      expect(find.text('10x'), findsOneWidget);

      // Verify speed chips
      expect(find.text('السرعة: '), findsOneWidget);
      expect(find.text('0.75x'), findsOneWidget);
      expect(find.text('1.0x'), findsOneWidget);

      // Test tapping a repetition count
      await tester.tap(find.text('5x'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Test tapping speed chip
      await tester.tap(find.text('0.75x'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Physical Device High-Density screen (Galaxy Note 8: 1440x2960 @ 3.5 DPR) renders 0 overflows across all 3 sheets/bars', (tester) async {
      // 1440 x 2960 physical pixels at 3.5 DPR = 411.4 x 845.7 logical dp
      tester.view.physicalSize = const Size(1440, 2960);
      tester.view.devicePixelRatio = 3.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildReaderTestApp(db: db));
      await tester.pumpAndSettle();

      // Check AppBar has 0 overflow
      expect(tester.takeException(), isNull);
      expect(find.byType(AppBar), findsOneWidget);

      // Open Ayah action sheet
      await tester.tap(find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'));
      await tester.pumpAndSettle();

      // Zero vertical overflow (fixes previous ~244px overflow)
      expect(tester.takeException(), isNull);

      // Open Tajweed modal
      await tester.tap(find.text('تعلّم النطق والتجويد (تكرار الآية)'));
      await tester.pumpAndSettle();

      // Zero horizontal overflow (fixes previous ~68px overflow)
      expect(tester.takeException(), isNull);
      expect(find.text('10x'), findsOneWidget);
      expect(find.text('1.0x'), findsOneWidget);
    });

    testWidgets('Increased text scaling (1.5x) preserves layout integrity without render overflow', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      await tester.pumpWidget(_buildReaderTestApp(db: db));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      // Open Ayah action sheet
      await tester.tap(find.textContaining('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Open Pronunciation modal
      await tester.tap(find.text('تعلّم النطق والتجويد (تكرار الآية)'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Verify chips are still selectable
      await tester.tap(find.text('3x'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Page Jump Dialog title renders without overflow on narrow width (320px) and controls are fully usable', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildReaderTestApp(db: db));
      await tester.pumpAndSettle();

      // Open overflow menu
      final moreMenuButton = find.byIcon(Icons.more_vert);
      await tester.tap(moreMenuButton);
      await tester.pumpAndSettle();

      // Open Page Jump Dialog
      final pageJumpItem = find.text('الانتقال لرقم الصفحة');
      expect(pageJumpItem, findsOneWidget);
      await tester.tap(pageJumpItem);
      await tester.pumpAndSettle();

      // Verify no RenderFlex overflow exception
      expect(tester.takeException(), isNull);

      // Verify title and icon are present
      expect(find.text('الانتقال إلى صفحة المصحف'), findsOneWidget);
      expect(find.byIcon(Icons.auto_stories), findsWidgets);

      // Verify text input field is present and usable
      final textField = find.byType(TextFormField);
      expect(textField, findsOneWidget);
      await tester.enterText(textField, '42');
      await tester.pumpAndSettle();

      // Verify action buttons are present and clickable
      final cancelButton = find.text('إلغاء');
      expect(cancelButton, findsOneWidget);
      await tester.tap(cancelButton);
      await tester.pumpAndSettle();

      // Dialog is dismissed
      expect(find.text('الانتقال إلى صفحة المصحف'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Page Jump Dialog title renders without overflow on Galaxy Note 8 metrics (1440x2960 @ 3.5 DPR)', (tester) async {
      // 1440 x 2960 physical pixels at 3.5 DPR = 411.4 x 845.7 logical dp
      tester.view.physicalSize = const Size(1440, 2960);
      tester.view.devicePixelRatio = 3.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildReaderTestApp(db: db));
      await tester.pumpAndSettle();

      // Open overflow menu
      final moreMenuButton = find.byIcon(Icons.more_vert);
      await tester.tap(moreMenuButton);
      await tester.pumpAndSettle();

      // Tap Page Jump menu item
      await tester.tap(find.text('الانتقال لرقم الصفحة'));
      await tester.pumpAndSettle();

      // Explicit verification: zero RenderFlex overflow (fixing previous ~8.1px overflow)
      expect(tester.takeException(), isNull);
      expect(find.text('الانتقال إلى صفحة المصحف'), findsOneWidget);

      // Verify dialog buttons
      final jumpButton = find.text('انتقال');
      expect(jumpButton, findsOneWidget);
      final cancelButton = find.text('إلغاء');
      expect(cancelButton, findsOneWidget);

      // Tap cancel to close cleanly
      await tester.tap(cancelButton);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Translation menu item and chip explicitly display ClearQuran translation identity as default', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildReaderTestApp(db: db));
      await tester.pumpAndSettle();

      // Verify chip displays ClearQuran (Talal Itani) as active default
      expect(find.text('ترجمة المعنى (طلال عيتاني)'), findsOneWidget);

      // Open overflow menu
      final moreMenuButton = find.byIcon(Icons.more_vert);
      await tester.tap(moreMenuButton);
      await tester.pumpAndSettle();

      // Verify overflow menu item explicitly mentions ClearQuran
      expect(find.text('ترجمة المعاني (طلال عيتاني - ClearQuran)'), findsOneWidget);

      // Tap outside to close menu
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Translation edition displays ClearQuran and excludes uncleared options', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildReaderTestApp(db: db));
      await tester.pumpAndSettle();

      // Initial default is ClearQuran
      expect(find.text('ترجمة المعنى (طلال عيتاني)'), findsOneWidget);

      // Open overflow menu
      final moreMenuButton = find.byIcon(Icons.more_vert);
      await tester.tap(moreMenuButton);
      await tester.pumpAndSettle();

      // Verify uncleared translation switch options are NOT present
      expect(find.text('التبديل إلى ترجمة بيكثال (1930)'), findsNothing);

      // Tap translation edition menu item
      final editionItem = find.text('اختيار ترجمة المعنى...');
      expect(editionItem, findsOneWidget);
      await tester.tap(editionItem);
      await tester.pumpAndSettle();

      // Verify the edition dialog is displayed with ClearQuran verification info
      expect(find.text('ترجمة معاني القرآن الكريم'), findsOneWidget);
      expect(find.text('ترجمة طلال عيتاني (The Clear Quran)'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });
  });
}

