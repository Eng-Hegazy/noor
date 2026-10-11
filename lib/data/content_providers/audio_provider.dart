/// Abstracts reciter audio access. V1 audio is never bundled in the app
/// binary (per the approved plan) — implementations of this interface
/// handle on-demand streaming + offline downloads, with full support for
/// both ayah-by-ayah and surah-by-surah playback.
abstract interface class AudioProvider {
  Future<List<Reciter>> getAvailableReciters();

  /// Returns direct remote or cached URL for an individual verse.
  Future<String> getAyahAudioUrl({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  });

  /// Downloads an individual verse audio file and returns its local file path.
  Future<String> downloadAyahAudio({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
    void Function(double progress)? onProgress,
  });

  /// Checks if an individual verse audio file is already cached/downloaded locally.
  Future<bool> isAyahDownloaded({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  });

  /// Deletes an individual verse audio file from local storage.
  Future<void> deleteDownloadedAyah({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  });

  /// Returns the local file path once downloaded; reports
  /// progress via [onProgress] during download.
  Future<String> downloadSurahAudio({
    required String reciterId,
    required int surahNumber,
    void Function(double progress)? onProgress,
  });

  Future<void> deleteDownloadedAudio({
    required String reciterId,
    required int surahNumber,
  });

  Future<bool> isDownloaded({
    required String reciterId,
    required int surahNumber,
  });

  Future<String> getAudioUrl({
    required String reciterId,
    required int surahNumber,
  });

  /// Returns total bytes occupied by a reciter on local disk.
  Future<int> getDownloadedBytes({
    required String reciterId,
  });

  /// Deletes all downloaded audio for a given reciter.
  Future<void> deleteReciterAudio({
    required String reciterId,
  });
}

class Reciter {
  const Reciter({
    required this.id,
    required this.name,
    this.nameArabic = '',
    required this.sourceName,
    required this.sourceAttributionUrl,
    this.quality = '128 kbps',
    this.estimatedSizeMb = 1200,
  });

  final String id;
  final String name;
  final String nameArabic;

  /// e.g. 'King Fahd Glorious Qur\'an Printing Complex' / 'Egyptian Radio'
  final String sourceName;
  final String sourceAttributionUrl;
  final String quality;
  final int estimatedSizeMb;
}
