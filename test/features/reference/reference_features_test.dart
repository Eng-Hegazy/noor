import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/data/repositories/family_profiles_repository.dart';
import 'package:noor/features/reference/presentation/screens/alphabet_guide_screen.dart';
import 'package:noor/features/reference/presentation/screens/hajj_umrah_guide_screen.dart';
import 'package:noor/features/reference/presentation/screens/names_of_allah_screen.dart';
import 'package:noor/features/reference/presentation/screens/prayer_guide_screen.dart';
import 'package:noor/features/settings/presentation/screens/content_provenance_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildTestableWidget(Widget child, {Locale locale = const Locale('ar')}) {
    return ProviderScope(
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  group('NamesOfAllahScreen Tests', () {
    testWidgets('renders list of Names and filters by search query', (tester) async {
      await tester.pumpWidget(buildTestableWidget(const NamesOfAllahScreen()));
      await tester.pumpAndSettle();

      expect(find.text('أسماء الله الحسنى'), findsOneWidget);
      expect(find.text('الرَّحْمَـٰنُ'), findsOneWidget);

      // Search for 'القدوس' without diacritics
      await tester.enterText(find.byType(TextField), 'القدوس');
      await tester.pumpAndSettle();

      expect(find.text('القُدُّوسُ'), findsOneWidget);

      // Tap on Al-Quddus to open detail sheet
      await tester.tap(find.text('القُدُّوسُ'));
      await tester.pumpAndSettle();

      // Check sheet details
      expect(find.text('المعنى والدلالة الإيمانية:'), findsOneWidget);
      expect(find.text('Al-Quddoos'), findsWidgets);
      expect(find.text('4 / 99'), findsOneWidget);
    });
  });

  group('PrayerGuideScreen Tests', () {
    testWidgets('renders wudu tab and switches to salah tab', (tester) async {
      await tester.pumpWidget(buildTestableWidget(const PrayerGuideScreen()));
      await tester.pumpAndSettle();

      expect(find.text('دليل صفة الوضوء والصلاة'), findsOneWidget);
      expect(find.text('صفة الوضوء'), findsOneWidget);
      expect(find.text('صفة الصلاة'), findsOneWidget);

      // Wudu step present
      expect(find.text('النية والتسمية'), findsOneWidget);

      // Switch to Salah tab
      await tester.tap(find.text('صفة الصلاة'));
      await tester.pumpAndSettle();

      expect(find.text('استقبال القبلة وتكبيرة الإحرام'), findsOneWidget);
    });
  });

  group('HajjUmrahGuideScreen Tests', () {
    testWidgets('renders Umrah steps and tracks progress', (tester) async {
      await tester.pumpWidget(buildTestableWidget(const HajjUmrahGuideScreen()));
      await tester.pumpAndSettle();

      expect(find.text('دليل الحج والعمرة التفاعلي'), findsOneWidget);
      expect(find.text('متابعة خطوات العمرة'), findsOneWidget);
      expect(find.text('0 / 4'), findsOneWidget);

      // Toggle first step
      final checkIcons = find.byIcon(Icons.radio_button_unchecked);
      expect(checkIcons, findsWidgets);

      await tester.tap(checkIcons.first);
      await tester.pumpAndSettle();

      expect(find.text('1 / 4'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      // Switch to Hajj tab
      await tester.tap(find.text('صفة الحج'));
      await tester.pumpAndSettle();

      expect(find.text('متابعة خطوات الحج'), findsOneWidget);
      expect(find.text('0 / 6'), findsOneWidget);
    });
  });

  group('AlphabetGuideScreen Tests', () {
    testWidgets('renders alphabet grid and Tajweed rules', (tester) async {
      await tester.pumpWidget(buildTestableWidget(const AlphabetGuideScreen()));
      await tester.pumpAndSettle();

      expect(find.text('الحروف والتجويد'), findsOneWidget);
      expect(find.text('ا'), findsOneWidget);
      expect(find.text('أَلِف'), findsOneWidget);

      // Tap on letter 'ا'
      await tester.tap(find.text('أَلِف'));
      await tester.pumpAndSettle();

      expect(find.text('أشكال الحرف في الكلمة:'), findsOneWidget);
      expect(find.text('مخرج الحرف:'), findsOneWidget);

      // Close bottom sheet
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      // Switch to Tajweed tab
      await tester.tap(find.text('أحكام التجويد'));
      await tester.pumpAndSettle();

      expect(find.text('أحكام النون الساكنة والتنوين'), findsOneWidget);
      expect(find.text('١. الإظهار الحلقي'), findsOneWidget);
      expect(find.text('٢. الإدغام'), findsOneWidget);
    });
  });

  group('ContentProvenanceScreen Tests', () {
    testWidgets('renders verified licenses and legal texts', (tester) async {
      await tester.pumpWidget(buildTestableWidget(const ContentProvenanceScreen()));
      await tester.pumpAndSettle();

      expect(find.text('سجل الأمانة العلمية والتراخيص'), findsOneWidget);
      expect(find.text('نص المصحف الشريف بالرسم العثماني'), findsOneWidget);
      expect(find.text('ترخيص المشاع الإبداعي نَسْبُ المُصنَّف 3.0 (CC BY 3.0)'), findsOneWidget);
      expect(find.text('ترجمة معاني القرآن الكريم (الإنجليزية)'), findsOneWidget);

      // Scroll to view font and privacy items
      await tester.scrollUntilVisible(
        find.text('الخط القرآني المطبوع (خط أميري)'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('الخط القرآني المطبوع (خط أميري)'), findsOneWidget);
    });
  });

  group('FamilyProfilesRepository Tests', () {
    test('manages multiple independent family profiles', () async {
      final repo = FamilyProfilesRepository();

      // Initial state has default profile
      var profiles = await repo.getProfiles();
      expect(profiles.length, 1);
      expect(profiles.first.isCurrent, isTrue);

      // Add profile
      await repo.addProfile('فاطمة');
      profiles = await repo.getProfiles();
      expect(profiles.length, 2);
      expect(profiles.any((p) => p.name == 'فاطمة'), isTrue);

      // Switch to new profile
      final fatimah = profiles.firstWhere((p) => p.name == 'فاطمة');
      await repo.switchProfile(fatimah.id);

      profiles = await repo.getProfiles();
      final active = profiles.firstWhere((p) => p.isCurrent);
      expect(active.name, 'فاطمة');

      // Delete non-active profile
      final firstProfile = profiles.firstWhere((p) => p.name != 'فاطمة');
      await repo.deleteProfile(firstProfile.id);

      profiles = await repo.getProfiles();
      expect(profiles.length, 1);
      expect(profiles.first.name, 'فاطمة');
    });
  });
}
