import 'package:drift/drift.dart';
import '../noor_database.dart';

/// Migration from Schema Version 1 to Schema Version 2.
///
/// Changes:
/// - Creates [DailyWorshipRecords] table for consolidated SQLite worship habit tracking.
/// - Creates [KhatmahPlans] table for consolidated SQLite Khatmah plan tracking.
///
/// Guarantees:
/// - Strictly non-destructive & additive: creates new tables without altering or dropping
///   any existing tables or columns.
Future<void> migrateFrom1To2(Migrator migrator, NoorDatabase db) async {
  await migrator.createTable(db.dailyWorshipRecords);
  await migrator.createTable(db.khatmahPlans);
}
