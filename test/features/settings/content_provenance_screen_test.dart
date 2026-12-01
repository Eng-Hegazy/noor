import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/settings/presentation/screens/content_provenance_screen.dart';

Widget _buildProvenanceTestApp({Locale locale = const Locale('en')}) {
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
      home: const ContentProvenanceScreen(),
    ),
  );
}

void main() {
  group('ContentProvenanceScreen Legal Integrity Tests', () {
    testWidgets('English UI does not imply positive clearance or public domain while review is ongoing', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildProvenanceTestApp(locale: const Locale('en')));
      await tester.pumpAndSettle();

      // Verify the screen renders
      expect(find.text('Content Provenance & Rights'), findsOneWidget);
      expect(find.text('English Meaning Translation'), findsOneWidget);

      // Verify exact neutral review wording is present
      expect(find.text('Under Legal Review (Not Distribution Clearance)'), findsOneWidget);
      expect(
        find.textContaining('Exact translation edition and territorial distribution rights are under formal legal review'),
        findsOneWidget,
      );
      expect(
        find.textContaining('does not constitute distribution clearance or a legal determination for any jurisdiction'),
        findsOneWidget,
      );

      // STRICT NEGATIVE ASSERTIONS FOR THE TRANSLATION ITEM:
      // Must NOT state "Public Domain in select jurisdictions"
      expect(find.textContaining('Public Domain in select jurisdictions', findRichText: true), findsNothing);
      expect(find.textContaining('public domain in select', findRichText: true), findsNothing);

      // Must NOT state "Statutory copyright has expired"
      expect(find.textContaining('Statutory copyright has expired', findRichText: true), findsNothing);
      expect(find.textContaining('has expired in select', findRichText: true), findsNothing);
      expect(find.textContaining('expired in', findRichText: true), findsNothing);

      // Must NOT contain "worldwide" anywhere in the provenance screen
      expect(find.textContaining('worldwide', findRichText: true), findsNothing);
      expect(find.textContaining('Worldwide', findRichText: true), findsNothing);

      // Must NOT contain "free of commercial copyright"
      expect(find.textContaining('completely free of commercial copyright', findRichText: true), findsNothing);
      expect(find.textContaining('free of commercial copyright', findRichText: true), findsNothing);

      // Verify strict fail-closed audio policy is clearly stated
      expect(find.text('Audio Recitation Licensing Policy'), findsOneWidget);
      expect(find.textContaining('blocked fail-closed', findRichText: true), findsOneWidget);

      // Verify ClearQuran attribution is present
      expect(find.text('The Clear Quran Translation (Talal Itani)'), findsOneWidget);
      expect(find.textContaining('Translation by Talal Itani, ClearQuran.com', findRichText: true), findsWidgets);

      // Verify verified Aaqib Azeez recitation is present
      expect(find.text('Verified Quran Audio Recitation (Qari Anas Adam)'), findsOneWidget);
      expect(find.textContaining('Anasskoko', findRichText: true), findsWidgets);

      // Verify HadeethEnc Supplications collection is present
      expect(find.text('HadeethEnc Verified Supplications Collection'), findsOneWidget);
      expect(find.textContaining('25 verified prophetic supplications from Sunnah collections', findRichText: true), findsOneWidget);
    });

    testWidgets('Arabic UI does not imply positive clearance or public domain while review is ongoing', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildProvenanceTestApp(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Verify the screen renders in Arabic
      expect(find.text('سجل الأمانة العلمية والتراخيص'), findsOneWidget);
      expect(find.text('ترجمة معاني القرآن الكريم (الإنجليزية)'), findsOneWidget);

      // Verify exact neutral review wording is present
      expect(find.text('قيد المراجعة القانونية (لا يُعد تصريحاً بالتوزيع)'), findsOneWidget);
      expect(
        find.textContaining('تخضع طبعة الترجمة وحقوق التوزيع الإقليمي لمراجعة قانونية متخصصة'),
        findsOneWidget,
      );
      expect(
        find.textContaining('لا يُعد هذا العرض تصريحاً بالتوزيع أو إقراراً بسقوط حقوق النشر'),
        findsOneWidget,
      );

      // STRICT NEGATIVE ASSERTIONS FOR THE TRANSLATION ITEM:
      // Must NOT claim "ملكية عامة في نطاقات محددة"
      expect(find.textContaining('ملكية عامة في نطاقات محددة', findRichText: true), findsNothing);

      // Must NOT claim "سقطت حقوق النشر"
      expect(find.textContaining('سقطت حقوق النشر', findRichText: true), findsNothing);
      expect(find.textContaining('سقطت حقوقها المالية', findRichText: true), findsNothing);

      // Must NOT claim "ملكية عامة دولية"
      expect(find.textContaining('ملكية عامة دولية', findRichText: true), findsNothing);

      // Must NOT claim "خالية من حقوق النشر التجارية"
      expect(find.textContaining('خالية من حقوق النشر التجارية', findRichText: true), findsNothing);

      // Verify fail-closed audio policy in Arabic
      expect(find.text('سياسة تراخيص التلاوات الصوتية'), findsOneWidget);
      expect(find.textContaining('Fail-Closed', findRichText: true), findsWidgets);

      // Verify ClearQuran attribution in Arabic
      expect(find.text('ترجمة القرآن الواضح (The Clear Quran)'), findsOneWidget);
      expect(find.textContaining('Translation by Talal Itani, ClearQuran.com', findRichText: true), findsWidgets);

      // Verify verified Aaqib Azeez recitation in Arabic
      expect(find.text('التلاوة الصوتية المعتمدة (القارئ أنس آدم)'), findsOneWidget);

      // Verify HadeethEnc Supplications collection is present in Arabic
      expect(find.text('مجموعة الأدعية النبوية الموثقة (HadeethEnc.com)'), findsOneWidget);
      expect(find.textContaining('٢٥ دعاءً وذكراً نبوياً موثقاً من أمهات كتب السنة', findRichText: true), findsOneWidget);
    });
  });
}
