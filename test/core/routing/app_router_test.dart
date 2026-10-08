import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/routing/app_error_screen.dart';
import 'package:noor/core/routing/app_router.dart';
import 'package:noor/features/home/presentation/screens/home_screen.dart';

Widget _buildTestApp({Locale locale = const Locale('en')}) {
  return ProviderScope(
    child: MaterialApp.router(
      locale: locale,
      routerConfig: appRouter,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  testWidgets('valid route navigates to the expected screen', (tester) async {
    appRouter.go('/home');
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text("Qur'an"), findsOneWidget);
    expect(find.text('Prayer & Qibla'), findsOneWidget);
  });

  testWidgets('invalid route displays localized NOOR error UI and allows return to home',
      (tester) async {
    appRouter.go('/non-existent-route-xyz');
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    expect(find.byType(AppErrorScreen), findsOneWidget);
    expect(find.text('Page Not Found'), findsWidgets);
    expect(
      find.text('The requested screen could not be found.'),
      findsOneWidget,
    );
    expect(find.text('Return to Home'), findsOneWidget);

    // Tap return button and verify safe navigation to /home
    await tester.tap(find.text('Return to Home'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('invalid route in Arabic displays localized Arabic error UI',
      (tester) async {
    appRouter.go('/non-existent-route-ar');
    await tester.pumpWidget(_buildTestApp(locale: const Locale('ar')));
    await tester.pumpAndSettle();

    expect(find.byType(AppErrorScreen), findsOneWidget);
    expect(find.text('الصفحة غير موجودة'), findsWidgets);
    expect(
      find.text('تعذر العثور على الصفحة المطلوبة.'),
      findsOneWidget,
    );
    expect(find.text('العودة إلى الرئيسية'), findsOneWidget);
  });
}
