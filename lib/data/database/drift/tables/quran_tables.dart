import 'package:drift/drift.dart';
import 'content_provenance_tables.dart';

/// Chapter (surah) metadata — names, ayah counts, revelation place.
/// Static reference data, imported once from Tanzil, never user-editable.
class Surahs extends Table {
  IntColumn get number => integer()(); // 1..114
  TextColumn get nameArabic => text()();
  TextColumn get nameTransliteration => text()();
  TextColumn get nameEnglish => text()();
  IntColumn get ayahCount => integer()();
  TextColumn get revelationPlace => text()(); // 'meccan' | 'medinan'

  @override
  Set<Column> get primaryKey => {number};
}

/// One row per ayah. `contentId` in ReligiousContentItems is the
/// authority for the actual Arabic text/provenance — this table adds
/// Qur'an-specific structural indexing (surah/ayah numbers, juz, page)
/// on top of that shared content model rather than duplicating the text.
class QuranAyahs extends Table {
  TextColumn get contentId =>
      text().references(ReligiousContentItems, #contentId)();
  IntColumn get surahNumber => integer().references(Surahs, #number)();
  IntColumn get ayahNumberInSurah => integer()();
  IntColumn get juz => integer()();
  IntColumn get page => integer()();

  @override
  Set<Column> get primaryKey => {contentId};

  @override
  List<Set<Column>> get uniqueKeys => [
        {surahNumber, ayahNumberInSurah},
      ];
}

