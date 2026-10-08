import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/navigation/app_shell.dart';
import 'package:noor/core/theme/app_theme.dart';

Widget _buildShellTestApp({
  required Widget child,
  int currentIndex = 0,
}) {
  return MaterialApp(
    theme: AppTheme.light(),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: AppShell(
      currentIndex: currentIndex,
      child: child,
    ),
  );
}

void main() {
  group('AppShell', () {
    testWidgets('renders exactly 4 approved bottom navigation destinations', (tester) async {
      await tester.pumpWidget(
        _buildShellTestApp(
          child: const Center(child: Text('Shell Content')),
        ),
      );
      await tester.pumpAndSettle();

      // Content rendered
      expect(find.text('Shell Content'), findsOneWidget);

      // Exactly 4 destinations: Home, Qur'an, Prayer & Qibla, Remembrance
      expect(find.byType(NavigationDestination), findsNWidgets(4));
      expect(find.text('Home'), findsOneWidget);
      expect(find.text("Qur'an"), findsOneWidget);
      expect(find.text('Prayer & Qibla'), findsOneWidget);
      expect(find.text('Remembrance'), findsOneWidget);

      // Strictly NO 5th "More" or "Tools" tab
      expect(find.text('More'), findsNothing);
      expect(find.text('Tools'), findsNothing);
    });
  });
}
