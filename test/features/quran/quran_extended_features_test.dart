import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/localization/generated/app_localizations.dart';
import 'package:noor/core/providers/database_providers.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/models/user_note.dart';
import 'package:noor/data/repositories/quran_repository.dart';
import 'package:noor/data/repositories/user_notes_repository.dart';
import 'package:noor/features/quran/presentation/screens/quran_home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NoorDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = NoorDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildTestableWidget(
    Widget child, {
    List<Override> overrides = const [],
    Locale locale = const Locale('ar'),
  }) {
    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        ...overrides,
      ],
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

  test('DatabaseQuranRepository getFirstAyahOfPage handles database queries safely', () async {
    final repo = DatabaseQuranRepository(db);
    final ayah = await repo.getFirstAyahOfPage(1);
    // In empty memory database, it safely returns null without throwing
    expect(ayah, isNull);
  });

  test('UserNotesRepository saves, reads, and deletes reflection notes', () async {
    final repo = UserNotesRepository(db);
    final note = UserNote(
      id: 'test_note_1',
      title: 'تدبر آية الكرسي',
      content: 'الله لا إله إلا هو الحي القيوم - أعظم آية في كتاب الله',
      surahNumber: 2,
      ayahNumber: 255,
      tags: const ['تدبر', 'عقيدة'],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await repo.saveNote(note);
    final notes = await repo.getNotes();
    expect(notes.length, 1);
    expect(notes.first.title, 'تدبر آية الكرسي');
    expect(notes.first.surahNumber, 2);
    expect(notes.first.ayahNumber, 255);

    final ayahNotes = await repo.getNotesForAyah(2, 255);
    expect(ayahNotes.length, 1);

    await repo.deleteNote('test_note_1');
    final afterDelete = await repo.getNotes();
    expect(afterDelete.isEmpty, isTrue);
  });

  testWidgets('QuranHomeScreen displays 4 tabs including Notes tab', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(buildTestableWidget(const QuranHomeScreen()));
    await tester.pumpAndSettle();

    // Verify TabBar has the 4 tabs
    expect(find.byType(TabBar), findsOneWidget);
    expect(find.text('سورة'), findsOneWidget);
    expect(find.text('جزء'), findsOneWidget);
    expect(find.text('العلامات المرجعية'), findsOneWidget);
    expect(find.text('الخواطر'), findsOneWidget);

    // Switch to Notes tab
    await tester.tap(find.text('الخواطر'));
    await tester.pumpAndSettle();

    // Empty state should be visible initially
    expect(find.text('لا توجد خواطر وتأملات مسجلة بعد'), findsOneWidget);
    expect(find.text('بدء التلاوة والتدبر'), findsOneWidget);
  });

  testWidgets('QuranHomeScreen renders reflection note card when note exists', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repo = UserNotesRepository(db);
    await repo.saveNote(
      UserNote(
        id: 'note_2',
        title: 'فائدة تدبرية',
        content: 'معنى الصمد: السيد الذي يصمد إليه في الحوائج',
        surahNumber: 112,
        ayahNumber: 2,
        tags: const ['تفسير'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    await tester.pumpWidget(
      buildTestableWidget(
        const QuranHomeScreen(),
        overrides: [
          userNotesRepositoryProvider.overrideWithValue(repo),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Notes tab
    await tester.tap(find.text('الخواطر'));
    await tester.pumpAndSettle();

    expect(find.text('فائدة تدبرية'), findsOneWidget);
    expect(find.text('معنى الصمد: السيد الذي يصمد إليه في الحوائج'), findsOneWidget);
    expect(find.text('#تفسير'), findsOneWidget);
  });
}
