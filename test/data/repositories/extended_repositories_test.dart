import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/data/models/fasting_record.dart';
import 'package:noor/data/models/mosque_profile.dart';
import 'package:noor/data/models/qada_record.dart';
import 'package:noor/data/models/saved_place.dart';
import 'package:noor/data/models/user_note.dart';
import 'package:noor/data/repositories/family_profiles_repository.dart';
import 'package:noor/data/repositories/fasting_repository.dart';
import 'package:noor/data/repositories/home_config_repository.dart';
import 'package:noor/data/repositories/mosque_profile_repository.dart';
import 'package:noor/data/repositories/personal_habits_repository.dart';
import 'package:noor/data/repositories/qada_repository.dart';
import 'package:noor/data/repositories/saved_places_repository.dart';
import 'package:noor/data/repositories/user_notes_repository.dart';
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

  group('Extended Repositories & Data Models Unit Tests', () {
    test('HomeConfigRepository persists and reorders card configs', () async {
      final repo = HomeConfigRepository(db);
      final configs = await repo.getConfigs();
      expect(configs.isNotEmpty, isTrue);

      final toggled = configs.first.copyWith(isVisible: false);
      await repo.saveConfigs([toggled, ...configs.skip(1)]);

      final updated = await repo.getConfigs();
      expect(updated.first.isVisible, isFalse);
    });

    test('SavedPlacesRepository adds, updates, and deletes places', () async {
      final repo = SavedPlacesRepository(db);
      final initial = await repo.getPlaces();
      expect(initial.isNotEmpty, isTrue);

      const newPlace = SavedPlace(
        id: 'place_alexandria',
        name: 'Alexandria',
        nameArabic: 'الإسكندرية',
        latitude: 31.2001,
        longitude: 29.9187,
        timezoneId: 'Africa/Cairo',
        isDefault: false,
      );

      await repo.savePlace(newPlace);
      var places = await repo.getPlaces();
      expect(places.any((p) => p.id == 'place_alexandria'), isTrue);

      await repo.deletePlace('place_alexandria');
      places = await repo.getPlaces();
      expect(places.any((p) => p.id == 'place_alexandria'), isFalse);
    });

    test('PersonalHabitsRepository manages habits and daily completions', () async {
      final repo = PersonalHabitsRepository(db);
      final habits = await repo.getHabits();
      expect(habits.isNotEmpty, isTrue);

      const dateStr = '2026-10-16';
      final habitId = habits.first.id;

      var completed = await repo.getCompletedHabitIds(dateStr);
      expect(completed.contains(habitId), isFalse);

      final isNowDone = await repo.toggleHabitCompletion(habitId, dateStr);
      expect(isNowDone, isTrue);

      completed = await repo.getCompletedHabitIds(dateStr);
      expect(completed.contains(habitId), isTrue);

      // Untoggle
      final isUntoggled = await repo.toggleHabitCompletion(habitId, dateStr);
      expect(isUntoggled, isFalse);

      completed = await repo.getCompletedHabitIds(dateStr);
      expect(completed.contains(habitId), isFalse);
    });

    test('FastingRepository logs and removes fasted days', () async {
      final repo = FastingRepository(db);
      const dateStr = '2026-10-16';

      expect(await repo.isDateFasted(dateStr), isFalse);

      await repo.logFast(
        const FastingRecord(
          dateString: dateStr,
          type: FastingType.whiteDays,
        ),
      );

      expect(await repo.isDateFasted(dateStr), isTrue);

      await repo.removeFast(dateStr);
      expect(await repo.isDateFasted(dateStr), isFalse);
    });

    test('QadaRepository tracks prayer and fasting counts', () async {
      final repo = QadaRepository(db);
      var counters = await repo.getCounters();
      expect(counters.totalPrayers, equals(0));

      await repo.saveCounters(const QadaCounterState(fajr: 3, fastingDays: 2));
      counters = await repo.getCounters();
      expect(counters.fajr, equals(3));
      expect(counters.fastingDays, equals(2));
      expect(counters.totalPrayers, equals(3));
    });

    test('MosqueProfileRepository manages user mosque profile', () async {
      final repo = MosqueProfileRepository(db);
      final profile = MosqueProfile(
        id: 'mosque_local',
        name: 'Al-Nur Mosque',
        fajrIqama: '05:15',
        updatedAt: DateTime.now(),
      );

      await repo.saveProfile(profile);
      final list = await repo.getProfiles();
      expect(list.length, equals(1));
      expect(list.first.name, equals('Al-Nur Mosque'));
      expect(list.first.fajrIqama, equals('05:15'));

      await repo.deleteProfile('mosque_local');
      final empty = await repo.getProfiles();
      expect(empty.isEmpty, isTrue);
    });

    test('UserNotesRepository saves and filters notes for Ayah', () async {
      final repo = UserNotesRepository(db);
      final note = UserNote(
        id: 'note_1',
        title: 'Tadabbur Surah Al-Fatihah',
        content: 'Reflecting on Ar-Rahman Ar-Rahim...',
        surahNumber: 1,
        ayahNumber: 1,
        tags: ['tadabbur', 'mercy'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await repo.saveNote(note);
      final forAyah = await repo.getNotesForAyah(1, 1);
      expect(forAyah.length, equals(1));
      expect(forAyah.first.title, equals('Tadabbur Surah Al-Fatihah'));

      await repo.deleteNote('note_1');
      final afterDelete = await repo.getNotes();
      expect(afterDelete.isEmpty, isTrue);
    });

    test('FamilyProfilesRepository handles profile switching', () async {
      final repo = FamilyProfilesRepository();
      var profiles = await repo.getProfiles();
      expect(profiles.length, equals(1));
      expect(profiles.first.isCurrent, isTrue);

      await repo.addProfile('Child Profile');
      profiles = await repo.getProfiles();
      expect(profiles.length, equals(2));

      final child = profiles.firstWhere((p) => p.name == 'Child Profile');
      await repo.switchProfile(child.id);

      profiles = await repo.getProfiles();
      final active = profiles.firstWhere((p) => p.isCurrent);
      expect(active.name, equals('Child Profile'));
    });
  });
}
