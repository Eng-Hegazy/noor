import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noor/app/app.dart';

/// Smoke test: the app boots to the onboarding screen without throwing.
/// This will only pass once `flutter gen-l10n` has been run (it depends
/// on the generated AppLocalizations class) — see README.md.
void main() {
  testWidgets('app boots and shows the onboarding language screen',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NoorApp()));
    await tester.pumpAndSettle();

    expect(find.text('Choose your language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
  });
}
