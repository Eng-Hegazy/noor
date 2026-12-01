import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/data/repositories/hadeethenc_repository.dart';
import 'package:noor/features/hadith/presentation/screens/hadith_home_screen.dart';

Widget _buildHadithTestApp({Locale locale = const Locale('en'), required HadeethEncRepository encRepo}) {
  return ProviderScope(
    overrides: [
      hadeethEncRepositoryProvider.overrideWithValue(encRepo),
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
      home: const HadithHomeScreen(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HadeethEncRepository encRepo;

  setUpAll(() async {
    encRepo = HadeethEncRepository();
    final file = File('assets/database/hadeethenc_nawawi_snapshot.json');
    await encRepo.initialize(file.readAsStringSync());
  });

  group('HadithHomeScreen (WP-4.1 - Verified Arabic Hadith & Licensing Safety)', () {
    testWidgets('renders verified Arabic text, canonical attribution, and authorized translation notice in English', (tester) async {
      await tester.pumpWidget(_buildHadithTestApp(locale: const Locale('en'), encRepo: encRepo));
      await tester.pumpAndSettle();

      expect(find.text('Selected Forty Hadith (Verified Arabic Text)'), findsOneWidget);
      expect(find.textContaining('Actions are by intentions'), findsOneWidget);
      expect(find.textContaining('إنما الأعمال بالنيات'), findsWidgets);
      expect(find.textContaining('Sahih al-Bukhari 1, Sahih Muslim 1907'), findsOneWidget);
      expect(find.textContaining('Authorized English Translation (HadeethEnc)'), findsWidgets);
    });

    testWidgets('renders localized authorized translation notice in Arabic locale', (tester) async {
      await tester.pumpWidget(_buildHadithTestApp(locale: const Locale('ar'), encRepo: encRepo));
      await tester.pumpAndSettle();

      expect(find.text('مختارات من الأربعين النووية (المتن العربي المعتمد)'), findsOneWidget);
      expect(find.textContaining('الترجمة الإنجليزية المعتمدة (HadeethEnc)'), findsWidgets);
    });

    testWidgets('filters Hadith list when typing a query in search field', (tester) async {
      await tester.pumpWidget(_buildHadithTestApp(locale: const Locale('en'), encRepo: encRepo));
      await tester.pumpAndSettle();

      final searchField = find.byType(TextField);
      expect(searchField, findsOneWidget);

      await tester.enterText(searchField, 'intentions');
      await tester.pumpAndSettle();

      expect(find.textContaining('Actions are by intentions'), findsOneWidget);

      await tester.enterText(searchField, 'nonexistent query 12345');
      await tester.pumpAndSettle();

      expect(find.text('No matching Hadith found'), findsOneWidget);
    });
  });
}
