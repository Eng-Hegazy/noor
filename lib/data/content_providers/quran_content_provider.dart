import '../../domain/entities/ayah.dart';
import '../../domain/entities/translation.dart';

/// Abstracts where Qur'an text/translations come from. Feature code
/// depends only on this interface, never on a concrete source — the
/// approved plan requires that `QuranContentProvider` implementations
/// read from the local database (populated by the offline content
/// pipeline), not make live calls to any external API at app runtime.
abstract interface class QuranContentProvider {
  Future<List<Ayah>> getSurah(int surahNumber);

  Future<Ayah> getAyah(int surahNumber, int ayahNumberInSurah);

  Future<List<TranslationText>> getTranslationsForSurah(
    int surahNumber,
    String languageCode, {
    String? translationId,
  });

  Future<List<TranslationText>> getTransliterationsForSurah(
    int surahNumber,
  );
}
