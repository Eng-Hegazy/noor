import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/repositories/settings_repository.dart';

void main() {
  late NoorDatabase db;
  late SettingsRepository repository;

  setUp(() {
    db = NoorDatabase.forTesting(NativeDatabase.memory());
    repository = SettingsRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('SettingsRepository', () {
    test('retrieves default app settings and updates fields', () async {
      final initial = await repository.getSettings();
      expect(initial.languageCode, equals('en'));
      expect(initial.themeMode, equals('system'));
      expect(initial.calculationMethod, equals('muslim_world_league'));
      expect(initial.madhhab, equals('shafi'));

      await repository.updateLanguage('ar');
      await repository.updateThemeMode('dark');
      await repository.updateCalculationMethod('egyptian');
      await repository.updateMadhhab('hanafi');
      await repository.updateManualAdjustment(2.0);

      final updated = await repository.getSettings();
      expect(updated.languageCode, equals('ar'));
      expect(updated.themeMode, equals('dark'));
      expect(updated.calculationMethod, equals('egyptian'));
      expect(updated.madhhab, equals('hanafi'));
      expect(updated.manualAdjustmentMinutes, equals(2.0));
    });

    test('retrieves and updates notification preferences', () async {
      final initial = await repository.getNotificationPreferences();
      expect(initial['fajr'], isTrue);
      expect(initial['dhuhr'], isTrue);
      expect(initial['asr'], isTrue);
      expect(initial['maghrib'], isTrue);
      expect(initial['isha'], isTrue);

      await repository.setNotificationPreference(prayerName: 'fajr', enabled: false);
      await repository.setNotificationPreference(prayerName: 'asr', enabled: false);

      final updated = await repository.getNotificationPreferences();
      expect(updated['fajr'], isFalse);
      expect(updated['asr'], isFalse);
      expect(updated['dhuhr'], isTrue);
    });

    test('persists, updates, and resets tasbeeh counts', () async {
      const counterId = 'subhanallah';
      expect(await repository.getTasbeehCount(counterId), equals(0));

      await repository.setTasbeehCount(counterId, 33, targetCount: 33);
      expect(await repository.getTasbeehCount(counterId), equals(33));

      await repository.setTasbeehCount(counterId, 34);
      expect(await repository.getTasbeehCount(counterId), equals(34));

      await repository.resetTasbeehCount(counterId);
      expect(await repository.getTasbeehCount(counterId), equals(0));
    });
  });
}
