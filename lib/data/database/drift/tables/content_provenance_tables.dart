import 'package:drift/drift.dart';

/// Every religious-content source NOOR draws from (Tanzil, QuranEnc,
/// Sunnah.com, King Fahd Complex, ...), with the exact license and the
/// URL to the terms page that was actually read to verify it.
///
/// See /docs/content-licensing.md (content-import pipeline output) for the
/// audit trail behind each row. Nothing is inserted here without a
/// verified `licenseDocUrl`.
class ContentSources extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// e.g. 'Tanzil Project', 'QuranEnc.com', 'Sunnah.com',
  /// 'King Fahd Glorious Qur\'an Printing Complex'
  TextColumn get name => text().withLength(min: 1, max: 200)();

  TextColumn get sourceUrl => text()();

  /// e.g. 'CC BY 3.0', 'proprietary — permission pending',
  /// 'proprietary — republication permitted per QuranEnc terms'
  TextColumn get license => text()();

  TextColumn get attributionText => text()();

  /// The exact terms/about page used to verify this row. Required —
  /// never a secondhand summary of the license.
  TextColumn get licenseDocUrl => text()();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}

/// Content type discriminator, kept as a Dart enum for exhaustiveness
/// checking at the repository layer rather than a free-text column.
enum ReligiousContentType { quranAyah, hadith, adhkar, tafsir }

/// Content verification status. `unverified` is the default for anything
/// freshly imported by the content pipeline; nothing is presented to
/// users as `verified` without a human review step.
enum VerificationStatus { unverified, reviewed, verified }

/// One row per distinct piece of religious content, keyed by a stable,
/// deterministic content_id assigned by the content-import pipeline
/// (never by the app at runtime). The Arabic text, once imported, is
/// never modified in place — a correction creates a new content_version,
/// not an in-place edit, so the provenance trail stays intact.
class ReligiousContentItems extends Table {
  /// Deterministic ID from the import pipeline, e.g. 'quran:2:255' or
  /// 'hadith:bukhari:1:1'. NOT an autoincrement int — must be stable
  /// across re-imports so bookmarks/khatmah progress don't break.
  TextColumn get contentId => text()();

  TextColumn get type =>
      textEnum<ReligiousContentType>()();

  /// Null for translation-only rows (should not normally happen for
  /// Qur'an/Hadith, but the schema allows it rather than forcing a
  /// placeholder value into a field that must stay exact).
  TextColumn get arabicText => text().nullable()();

  /// Human-readable reference, e.g. 'Q2:255', 'Bukhari 1:1:1',
  /// 'An-Nawawi 40 Hadith #1'.
  TextColumn get reference => text()();

  IntColumn get sourceId =>
      integer().references(ContentSources, #id)();

  /// Hadith authenticity grade, where applicable. Null for Qur'an ayat.
  TextColumn get grade => text().nullable()();

  /// Who issued the grade — scholars can disagree, so this is stored
  /// per content item, not resolved to a single "the" grade.
  TextColumn get gradingScholar => text().nullable()();

  TextColumn get contentVersion => text()();

  DateTimeColumn get importedAt => dateTime()();

  DateTimeColumn get verifiedAt => dateTime().nullable()();

  // NOTE: the exact chaining of .textEnum<T>() with .withDefault() has
  // not been verified against drift ^2.18's actual API in this
  // environment (no SDK available to compile against). If
  // `dart run build_runner build` reports an error on this line, the
  // fix is almost certainly reordering these calls or using
  // `clientDefault` instead of `withDefault` for a non-const enum
  // default — flagging this specific line rather than presenting it as
  // confirmed-correct.
  TextColumn get verificationStatus => textEnum<VerificationStatus>()
      .withDefault(Constant(VerificationStatus.unverified.name))();

  @override
  Set<Column> get primaryKey => {contentId};
}

/// Translations are always a separate table, keyed by
/// (contentId, languageCode, translator) — never merged into or
/// overwriting the Arabic source row.
class Translations extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get contentId => text()
      .references(ReligiousContentItems, #contentId)();

  TextColumn get languageCode => text().withLength(min: 2, max: 10)();

  TextColumn get translator => text()();

  TextColumn get translatedText => text()();

  IntColumn get sourceId =>
      integer().references(ContentSources, #id)();

  TextColumn get translationVersion => text()();

  DateTimeColumn get lastUpdated => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {contentId, languageCode, translator},
      ];
}
