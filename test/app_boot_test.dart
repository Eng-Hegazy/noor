import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:noor/app/app.dart';
import 'package:noor/core/routing/onboarding_preferences.dart';
import 'package:noor/features/settings/presentation/screens/onboarding_language_screen.dart';

/// Smoke test: the app boots to the onboarding screen without throwing.
/// This will only pass once `flutter gen-l10n` has been run (it depends
/// on the generated AppLocalizations class) — see README.md.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    OnboardingPreferences.setForTesting(false);
  });

  testWidgets('app boots and shows the onboarding language screen',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NoorApp()));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingLanguageScreen), findsOneWidget);
    expect(find.text('اختر لغة التطبيق للمتابعة'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
  });
}
