import 'package:drift/drift.dart';

import '../content_providers/quran_content_provider.dart';
import '../database/drift/noor_database.dart';
import '../../domain/entities/ayah.dart';
import '../../domain/entities/content_provenance.dart';
import '../../domain/entities/translation.dart';

/// Reads Qur'an content from the local database and implements
/// [QuranContentProvider]. This is the *only* concrete implementation
/// features should ever be wired to — swapping the underlying source
/// (e.g. re-importing from a different verified edition) means changing
/// the content pipeline's output, not this class's call sites.
class DatabaseQuranRepository implements QuranContentProvider {
  DatabaseQuranRepository(this._db);

  final NoorDatabase _db;

  @override
  Future<List<Ayah>> getSurah(int surahNumber) async {
    final query = _db.select(_db.quranAyahs).join([
      innerJoin(
        _db.religiousContentItems,
        _db.religiousContentItems.contentId.equalsExp(
          _db.quranAyahs.contentId,
        ),
      ),
      innerJoin(
        _db.contentSources,
        _db.contentSources.id.equalsExp(
          _db.religiousContentItems.sourceId,
        ),
      ),
    ])
      ..where(_db.quranAyahs.surahNumber.equals(surahNumber))
      ..orderBy([OrderingTerm.asc(_db.quranAyahs.ayahNumberInSurah)]);

    final rows = await query.get();
    return rows.map(_rowToAyah).toList(growable: false);
  }

  @override
  Future<Ayah> getAyah(int surahNumber, int ayahNumberInSurah) async {
    final query = _db.select(_db.quranAyahs).join([
      innerJoin(
        _db.religiousContentItems,
        _db.religiousContentItems.contentId.equalsExp(
          _db.quranAyahs.contentId,
        ),
      ),
      innerJoin(
        _db.contentSources,
        _db.contentSources.id.equalsExp(
          _db.religiousContentItems.sourceId,
        ),
      ),
    ])
      ..where(
        _db.quranAyahs.surahNumber.equals(surahNumber) &
            _db.quranAyahs.ayahNumberInSurah.equals(ayahNumberInSurah),
      );

    final row = await query.getSingle();
    return _rowToAyah(row);
  }

  @override
  Future<List<TranslationText>> getTranslationsForSurah(
    int surahNumber,
    String languageCode,
  ) async {
    // TODO(content-pipeline): implement once the translation import
    // step (QuranEnc, per the approved audit) has populated the
    // `Translations` table. Throws rather than returning fabricated
    // data, per "do not create fake/demo religious content" — a caller
    // that hits this should surface a real error state, not silently
    // render nothing.
    throw UnimplementedError(
      'Translation import pipeline not yet run — see tool/content_import.',
    );
  }

  Ayah _rowToAyah(TypedResult row) {
    final ayahRow = row.readTable(_db.quranAyahs);
    final contentRow = row.readTable(_db.religiousContentItems);
    final sourceRow = row.readTableOrNull(_db.contentSources);

    if (sourceRow == null) {
      throw StateError(
        'Missing content source provenance for contentId: ${contentRow.contentId}. '
        'Every religious content item must link to a valid ContentSources record.',
      );
    }

    return Ayah(
      contentId: contentRow.contentId,
      surahNumber: ayahRow.surahNumber,
      ayahNumberInSurah: ayahRow.ayahNumberInSurah,
      arabicText: contentRow.arabicText ?? '',
      provenance: ContentProvenance(
        sourceName: sourceRow.name,
        license: sourceRow.license,
        attributionText: sourceRow.attributionText,
        licenseDocUrl: sourceRow.licenseDocUrl,
        verificationStatus: contentRow.verificationStatus.name,
      ),
    );
  }
}

