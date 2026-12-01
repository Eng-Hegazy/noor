import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/app/animated_splash_overlay.dart';

void main() {
  testWidgets('morphs from app icon to wordmark and reveals the app',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AnimatedSplashOverlay(
          child: Scaffold(body: Text('Home screen')),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('icon')), findsOneWidget);
    expect(find.text('Home screen'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.byKey(const ValueKey('wordmark')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.byKey(const ValueKey('wordmark')), findsNothing);
    expect(find.text('Home screen'), findsOneWidget);
  });

  testWidgets('skips the animation when reduced motion is enabled',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: AnimatedSplashOverlay(child: child ?? const SizedBox.shrink()),
        ),
        home: const Scaffold(body: Text('Home screen')),
      ),
    );

    expect(find.text('Home screen'), findsOneWidget);
    expect(find.byKey(const ValueKey('icon')), findsNothing);
  });
}
