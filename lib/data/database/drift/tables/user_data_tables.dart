import 'package:drift/drift.dart';
import 'content_provenance_tables.dart';
import 'quran_tables.dart';

/// All tables in this file are local-only, user-generated data — never
/// synced anywhere in V1 (no account required, per the product spec).

class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get contentId =>
      text().references(ReligiousContentItems, #contentId)();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  TextColumn get note => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {contentId},
      ];
}

/// Khatmah (complete Qur'an read-through) progress tracking.
/// One active khatmah at a time is the V1 assumption; multiple concurrent
/// khatmahs are a plausible V2 addition, not restructured for here.
class KhatmahProgress extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get targetCompletionDate => dateTime().nullable()();
  IntColumn get lastReadSurah => integer().nullable()();
  IntColumn get lastReadAyah => integer().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
}

class TasbeehCounters extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text()(); // e.g. 'SubhanAllah', custom label
  IntColumn get count => integer().withDefault(const Constant(0))();
  IntColumn get targetCount => integer().nullable()();
  DateTimeColumn get lastResetAt =>
      dateTime().withDefault(currentDateAndTime)();
}

/// Single-row table (id is always 1) for app-wide settings. Kept as a
/// table rather than SharedPreferences so settings participate in the
/// same backup/restore and migration story as everything else.
class AppSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get languageCode => text().withDefault(const Constant('en'))();
  TextColumn get themeMode =>
      text().withDefault(const Constant('system'))(); // light|dark|system
  TextColumn get calculationMethod =>
      text().withDefault(const Constant('muslim_world_league'))();
  TextColumn get madhhab => text().withDefault(const Constant('shafi'))();
  RealColumn get manualAdjustmentMinutes =>
      real().withDefault(const Constant(0.0))();

  @override
  Set<Column> get primaryKey => {id};
}

class NotificationPreferences extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get prayerName => text()(); // fajr|dhuhr|asr|maghrib|isha
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  IntColumn get offsetMinutes => integer().withDefault(const Constant(0))();
}

/// Tracks which reciter/surah audio files have been downloaded locally,
/// so the audio player knows what's available offline vs. needs a
/// download prompt. The actual audio bytes live in app storage, not
/// in the database — this is metadata only.
class DownloadedAudio extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get reciterId => text()();
  IntColumn get surahNumber => integer().references(Surahs, #number)();
  TextColumn get localFilePath => text()();
  IntColumn get fileSizeBytes => integer()();
  DateTimeColumn get downloadedAt => dateTime()();
  IntColumn get sourceId =>
      integer().references(ContentSources, #id)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {reciterId, surahNumber},
      ];
}

/// Daily worship habit tracking records (consolidated into SQLite Schema Version 2).
class DailyWorshipRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get dateString => text()(); // YYYY-MM-DD
  BoolColumn get fajr => boolean().withDefault(const Constant(false))();
  BoolColumn get dhuhr => boolean().withDefault(const Constant(false))();
  BoolColumn get asr => boolean().withDefault(const Constant(false))();
  BoolColumn get maghrib => boolean().withDefault(const Constant(false))();
  BoolColumn get isha => boolean().withDefault(const Constant(false))();
  IntColumn get quranPagesRead => integer().withDefault(const Constant(0))();
  BoolColumn get morningAdhkar => boolean().withDefault(const Constant(false))();
  BoolColumn get eveningAdhkar => boolean().withDefault(const Constant(false))();
  BoolColumn get sleepAdhkar => boolean().withDefault(const Constant(false))();
  BoolColumn get isExcused => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
        {dateString},
      ];
}

/// Active Khatmah configuration plans (consolidated into SQLite Schema Version 2).
class KhatmahPlans extends Table {
  IntColumn get id => integer().autoIncrement()();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  IntColumn get targetDays => integer().withDefault(const Constant(30))();
  DateTimeColumn get startDate => dateTime()();
  IntColumn get startPage => integer().withDefault(const Constant(1))();
  IntColumn get currentPage => integer().withDefault(const Constant(1))();
  IntColumn get dailyPagesReadToday => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastReadDate => dateTime()();
}

