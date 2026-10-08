import '../../domain/entities/translation.dart';

/// Separate from QuranContentProvider because translations exist for
/// Hadith/Adhkar content too, not just Qur'an ayat.
abstract interface class TranslationProvider {
  Future<TranslationText?> getTranslation(
    String contentId,
    String languageCode,
  );
}
