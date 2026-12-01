import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/sharing/presentation/screens/sharing_home_screen.dart';

Widget _buildSharingApp({
  Locale locale = const Locale('ar'),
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
      home: const SharingHomeScreen(),
    ),
  );
}

void main() {
  group('SharingHomeScreen - Verse & Hadith Share Card Generator (WP-4.3)', () {
    testWidgets('renders share card screen with Hadith/Ayah switch and controls', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_buildSharingApp(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Check titles & descriptions
      expect(find.text('صانع بطاقات الآيات والأحاديث'), findsOneWidget);
      expect(find.text('حديث'), findsOneWidget);
      expect(find.text('قرآن'), findsOneWidget);

      // Check card preview elements
      expect(find.text('﷽'), findsOneWidget);
      expect(find.text('نسخ النص'), findsOneWidget);
      expect(find.text('تصدير صورة'), findsOneWidget);
    });

    testWidgets('switching content type to Ayah displays Quranic verses', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_buildSharingApp(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Tap on 'قرآن' segment
      await tester.tap(find.text('قرآن'));
      await tester.pumpAndSettle();

      // Verify that Quranic verse text is displayed (Ayat al-Kursi)
      expect(find.textContaining('اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ'), findsOneWidget);
      expect(find.textContaining('آية الكرسي'), findsOneWidget);
    });

    testWidgets('switches card themes (Teal, Dark, Gold, Ivory)', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_buildSharingApp(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Tap on Dark theme button
      final darkFinder = find.bySemanticsLabel('داكن');
      expect(darkFinder, findsOneWidget);

      await tester.tap(darkFinder);
      await tester.pumpAndSettle();

      // Tap on Gold theme button
      final goldFinder = find.bySemanticsLabel('ذهبي');
      expect(goldFinder, findsOneWidget);

      await tester.tap(goldFinder);
      await tester.pumpAndSettle();
    });

    testWidgets('copies formatted text to clipboard', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_buildSharingApp(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('نسخ النص'));
      await tester.pump();

      expect(find.text('تم نسخ النص المنسق بنجاح إلى الحافظة!'), findsOneWidget);
    });

    testWidgets('can export share card as high-res PNG file', (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_buildSharingApp(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      final state = tester.state<SharingHomeScreenState>(find.byType(SharingHomeScreen));
      File? exportedFile;
      await tester.runAsync(() async {
        exportedFile = await state.exportCardPng(
          pixelRatio: 1.0,
          outputDirectory: Directory.systemTemp,
        );
      });

      expect(exportedFile, isNotNull);
      expect(exportedFile!.existsSync(), isTrue);
      expect(exportedFile!.lengthSync(), greaterThan(0));

      // Clean up exported test file
      if (exportedFile!.existsSync()) {
        exportedFile!.deleteSync();
      }
    });
  });
}
