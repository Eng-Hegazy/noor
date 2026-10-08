import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Verifies Arabic locale actually drives RTL text direction end to end
/// through MaterialApp's locale resolution — not just that an Arabic
/// string renders, but that layout direction follows it, since RTL
/// mirroring (not just text direction) is what the spec requires.
///
/// `GlobalWidgetsLocalizations.delegate` specifically must be present:
/// it's what resolves `Directionality` from the active locale. Without
/// it, MaterialApp falls back to English-only DefaultWidgetsLocalizations
/// and this test would pass or fail for the wrong reason regardless of
/// whether the app's actual RTL support works.
void main() {
  testWidgets('Arabic locale resolves to RTL text direction',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) {
            expect(Directionality.of(context), TextDirection.rtl);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('English locale resolves to LTR text direction',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) {
            expect(Directionality.of(context), TextDirection.ltr);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  });
}
