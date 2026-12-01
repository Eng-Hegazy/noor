import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/repositories/hadeethenc_repository.dart';
import 'package:noor/features/hadith/presentation/widgets/hadeethenc_detail_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HadeethEncRepository repository;

  setUpAll(() async {
    repository = HadeethEncRepository();
    final file = File('assets/database/hadeethenc_nawawi_snapshot.json');
    final jsonString = file.readAsStringSync();
    await repository.initialize(jsonString);
  });

  testWidgets('HadeethEncDetailSheet renders all 7 required transcript sections and metadata', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final entry = repository.getByNawawiNumber(1)!;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HadeethEncDetailSheet(entry: entry),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // 1. Attribution Header Banner
    expect(find.textContaining('HadeethEnc.com'), findsAtLeastNWidgets(1));
    expect(find.textContaining('ID: 66511'), findsOneWidget);
    expect(find.textContaining('Rowwad Translation Center'), findsAtLeastNWidgets(1));

    // 2. Hadith Number & Title
    expect(find.textContaining('Hadith 1'), findsOneWidget);
    expect(find.text(entry.title), findsOneWidget);

    // 3. Arabic Matn Section
    expect(find.text(entry.hadeethAr), findsOneWidget);

    // 4. Verbatim English Translation & Grade
    expect(find.text(entry.hadeeth), findsOneWidget);
    expect(find.text('Authentic'), findsOneWidget);

    // 5. Sharh Commentary & Deductions
    expect(find.text(entry.explanation), findsOneWidget);
    for (final hint in entry.hints) {
      expect(find.text(hint), findsOneWidget);
    }

    // 6. License & Feedback Policy Notice
    expect(find.textContaining('info@hadeethenc.com'), findsAtLeastNWidgets(1));

    // 7. Copy Action
    expect(find.text('Copy All Text'), findsOneWidget);
  });
}
