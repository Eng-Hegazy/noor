import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/repositories/settings_repository.dart';

void main() {
  late NoorDatabase db;
  late SettingsRepository repo;

  setUp(() {
    db = NoorDatabase.forTesting(NativeDatabase.memory());
    repo = SettingsRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('SettingsRepository - Tasbeeh & Adhkar Counters', () {
    test('persists and retrieves general tasbeeh counters', () async {
      await repo.setTasbeehCount('subhanallah', 33, targetCount: 33);
      final count = await repo.getTasbeehCount('subhanallah');
      expect(count, equals(33));

      await repo.setTasbeehCount('subhanallah', 34);
      final updated = await repo.getTasbeehCount('subhanallah');
      expect(updated, equals(34));

      await repo.resetTasbeehCount('subhanallah');
      final reset = await repo.getTasbeehCount('subhanallah');
      expect(reset, equals(0));
    });

    test('preserves adhkar count recorded today', () async {
      await repo.setTasbeehCount('adhkar_m1', 1, targetCount: 1);
      final count = await repo.getTasbeehCount('adhkar_m1');
      expect(count, equals(1));
    });

    test('automatically resets adhkar counter recorded on previous calendar day', () async {
      // Seed a record with yesterday's timestamp
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      await db.into(db.tasbeehCounters).insert(
            TasbeehCountersCompanion.insert(
              label: 'adhkar_m2',
              count: const Value(3),
              targetCount: const Value(3),
              lastResetAt: Value(yesterday),
            ),
          );

      // getTasbeehCount should detect the previous date and auto-reset to 0
      final count = await repo.getTasbeehCount('adhkar_m2');
      expect(count, equals(0));

      // In database, count should now be 0
      final inDb = await (db.select(db.tasbeehCounters)..where((t) => t.label.equals('adhkar_m2'))).getSingle();
      expect(inDb.count, equals(0));
    });
  });
}
