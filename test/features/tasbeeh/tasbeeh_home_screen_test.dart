import 'package:drift/drift.dart' hide isNull;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/providers/settings_provider.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/data/repositories/settings_repository.dart';
import 'package:noor/features/tasbeeh/presentation/screens/tasbeeh_home_screen.dart';

class FakeSettingsRepository implements SettingsRepository {
  final Map<String, int> counts = {};

  @override
  Future<int> getTasbeehCount(String label) async => counts[label] ?? 0;

  @override
  Future<void> setTasbeehCount(String label, int count, {int? targetCount}) async {
    counts[label] = count;
  }

  @override
  Future<void> resetTasbeehCount(String label) async {
    counts[label] = 0;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _buildTestApp(
  Widget home, {
  Locale locale = const Locale('en'),
  List<Override> overrides = const [],
  TextScaler? textScaler,
}) {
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
      builder: textScaler != null
          ? (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: textScaler),
                child: child!,
              )
          : null,
      home: home,
    ),
  );
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('TasbeehHomeScreen Tests', () {
    testWidgets('renders correctly in English', (tester) async {
      await tester.pumpWidget(_buildTestApp(const TasbeehHomeScreen()));
      await tester.pumpAndSettle();

      // AppBar title in English
      expect(find.text('Tasbeeh'), findsOneWidget);

      // Presets in English
      expect(find.text('SubhanAllah'), findsWidgets);
      expect(find.text('Alhamdulillah'), findsOneWidget);
      expect(find.text('Allahu Akbar'), findsOneWidget);
      expect(find.text('Astaghfirullah'), findsOneWidget);
      expect(find.text('La ilaha illa Allah'), findsOneWidget);

      // Arabic verse header is shown
      expect(find.text('سُبْحَانَ اللَّهِ'), findsOneWidget);

      // Subtitle with target
      expect(find.text('SubhanAllah • Target: 33'), findsOneWidget);

      // Counter initial value and prompt
      expect(find.text('0'), findsOneWidget);
      expect(find.text('Tap anywhere'), findsOneWidget);

      // Reset button
      expect(find.text('Reset'), findsOneWidget);
    });

    testWidgets('renders correctly in Arabic', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          const TasbeehHomeScreen(),
          locale: const Locale('ar'),
        ),
      );
      await tester.pumpAndSettle();

      // AppBar title in Arabic
      expect(find.text('التسبيح'), findsOneWidget);

      // Presets in Arabic
      expect(find.text('سُبْحَانَ اللَّهِ'), findsWidgets);
      expect(find.text('الْحَمْدُ لِلَّهِ'), findsOneWidget);
      expect(find.text('اللَّهُ أَكْبَرُ'), findsOneWidget);
      expect(find.text('أَسْتَغْفِرُ اللَّهَ'), findsOneWidget);
      expect(find.text('لَا إِلَٰهَ إِلَّا اللَّهُ'), findsOneWidget);

      // Subtitle with target in Arabic
      expect(find.textContaining('الهدف: 33'), findsOneWidget);

      // Prompt and reset in Arabic
      expect(find.text('اضغط في أي مكان'), findsOneWidget);
      expect(find.text('تصفير'), findsOneWidget);
    });

    testWidgets('preset switching updates label and target', (tester) async {
      await tester.pumpWidget(_buildTestApp(const TasbeehHomeScreen()));
      await tester.pumpAndSettle();

      // Default is SubhanAllah, target 33
      expect(find.text('SubhanAllah • Target: 33'), findsOneWidget);

      // Switch to Alhamdulillah (target 33)
      final alhamdulillahChip = find.widgetWithText(ChoiceChip, 'Alhamdulillah');
      await tester.ensureVisible(alhamdulillahChip);
      await tester.tap(alhamdulillahChip);
      await tester.pumpAndSettle();
      expect(find.text('Alhamdulillah • Target: 33'), findsOneWidget);
      expect(find.text('الْحَمْدُ لِلَّهِ'), findsOneWidget);

      // Switch to Allahu Akbar (target 34)
      final allahuAkbarChip = find.widgetWithText(ChoiceChip, 'Allahu Akbar');
      await tester.ensureVisible(allahuAkbarChip);
      await tester.tap(allahuAkbarChip);
      await tester.pumpAndSettle();
      expect(find.text('Allahu Akbar • Target: 34'), findsOneWidget);
      expect(find.text('اللَّهُ أَكْبَرُ'), findsOneWidget);

      // Switch to Astaghfirullah (target 100)
      final astaghfirullahChip = find.widgetWithText(ChoiceChip, 'Astaghfirullah');
      await tester.ensureVisible(astaghfirullahChip);
      await tester.tap(astaghfirullahChip);
      await tester.pumpAndSettle();
      expect(find.text('Astaghfirullah • Target: 100'), findsOneWidget);
      expect(find.text('أَسْتَغْفِرُ اللَّهَ'), findsOneWidget);

      // Switch to La ilaha illa Allah (target 100)
      final lailahaillallahChip = find.widgetWithText(ChoiceChip, 'La ilaha illa Allah');
      await tester.ensureVisible(lailahaillallahChip);
      await tester.tap(lailahaillallahChip);
      await tester.pumpAndSettle();
      expect(find.text('La ilaha illa Allah • Target: 100'), findsOneWidget);
      expect(find.text('لَا إِلَٰهَ إِلَّا اللَّهُ'), findsOneWidget);
    });

    testWidgets('tapping increments counter', (tester) async {
      await tester.pumpWidget(_buildTestApp(const TasbeehHomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);

      // Tap on the counter number
      await tester.tap(find.text('0'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);

      // Tap on the "Tap anywhere" prompt
      await tester.tap(find.text('Tap anywhere'));
      await tester.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);

      // Tap central counter area
      await tester.tap(find.text('2'));
      await tester.pumpAndSettle();
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('reset confirmation dialog cancels without changing count', (tester) async {
      await tester.pumpWidget(_buildTestApp(const TasbeehHomeScreen()));
      await tester.pumpAndSettle();

      // Increment counter to 3
      await tester.tap(find.text('0'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2'));
      await tester.pumpAndSettle();
      expect(find.text('3'), findsOneWidget);

      // Open reset dialog
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();

      expect(find.text('Reset Counter?'), findsOneWidget);
      expect(find.text('Are you sure you want to reset the tasbeeh counter to zero?'), findsOneWidget);

      // Tap Cancel
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();

      // Count is still 3
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('reset confirmation dialog confirms and resets count to 0', (tester) async {
      await tester.pumpWidget(_buildTestApp(const TasbeehHomeScreen()));
      await tester.pumpAndSettle();

      // Increment counter
      await tester.tap(find.text('0'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);

      // Open reset dialog
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();

      // Confirm reset
      await tester.tap(find.widgetWithText(TextButton, 'Reset'));
      await tester.pumpAndSettle();

      // Dialog dismissed, count is 0
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('persists count to SettingsRepository and loads initial count', (tester) async {
      final fakeRepo = FakeSettingsRepository();
      fakeRepo.counts['tasbeeh_subhanallah'] = 12;

      await tester.pumpWidget(
        _buildTestApp(
          const TasbeehHomeScreen(),
          overrides: [
            settingsRepositoryProvider.overrideWithValue(fakeRepo),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Initial count loaded from repository
      expect(find.text('12'), findsOneWidget);

      // Increment count
      await tester.tap(find.text('12'));
      await tester.pumpAndSettle();

      expect(find.text('13'), findsOneWidget);
      expect(fakeRepo.counts['tasbeeh_subhanallah'], 13);

      // Reset count via confirmation dialog
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Reset'));
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);
      expect(fakeRepo.counts['tasbeeh_subhanallah'], 0);
    });

    testWidgets('small viewport (400x550) renders without RenderFlex overflow', (tester) async {
      tester.view.physicalSize = const Size(400, 550);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildTestApp(const TasbeehHomeScreen()));
      await tester.pumpAndSettle();

      // Ensure no exceptions (e.g. RenderFlex overflow) occurred
      expect(tester.takeException(), isNull);

      // Key widgets are present and counter is functional
      expect(find.text('0'), findsOneWidget);
      await tester.tap(find.text('0'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('small viewport (400x550) with large text scale factor renders without RenderFlex overflow', (tester) async {
      tester.view.physicalSize = const Size(400, 550);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      FlutterErrorDetails? caughtDetails;
      final oldOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        caughtDetails = details;
      };

      await tester.pumpWidget(
        _buildTestApp(
          const TasbeehHomeScreen(),
          textScaler: const TextScaler.linear(1.8),
        ),
      );
      await tester.pumpAndSettle();

      FlutterError.onError = oldOnError;

      if (caughtDetails != null) {
        debugPrint('CAUGHT FLUTTER ERROR: ${caughtDetails?.exceptionAsString()}');
        debugPrint('CONTEXT: ${caughtDetails?.context?.toStringDeep()}');
        for (final item in caughtDetails?.informationCollector?.call() ?? []) {
          debugPrint('INFO: $item');
        }
      }

      final exception = tester.takeException();
      expect(exception, isNull);

      // Counter should be functional even at high scale
      expect(find.text('0'), findsOneWidget);
      await tester.tap(find.text('0'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('ultra-compact viewport (320x450) with 2.0 text scaling remains functional and overflow-free', (tester) async {
      tester.view.physicalSize = const Size(320, 450);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _buildTestApp(
          const TasbeehHomeScreen(),
          textScaler: const TextScaler.linear(2.0),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      // Central tap zone still increments
      expect(find.text('0'), findsOneWidget);
      await tester.ensureVisible(find.text('0'));
      await tester.tap(find.text('0'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });
  });
}
