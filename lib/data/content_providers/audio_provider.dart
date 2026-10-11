/// Abstracts reciter audio access. V1 audio is never bundled in the app
/// binary (per the approved plan) — implementations of this interface
/// handle on-demand download + local caching, not asset lookup.
abstract interface class AudioProvider {
  Future<List<Reciter>> getAvailableReciters();

  /// Returns the local file path once downloaded; throws/reports
  /// progress via [onProgress] during download. Never silently
  /// re-downloads a file that's already present locally.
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
}

class Reciter {
  const Reciter({
    required this.id,
    required this.name,
    required this.sourceName,
    required this.sourceAttributionUrl,
  });

  final String id;
  final String name;

  /// e.g. 'King Fahd Glorious Qur\'an Printing Complex' — every reciter
  /// must carry the source whose usage rights were actually verified;
  /// see the audit's B.5 table before adding a reciter here.
  final String sourceName;
  final String sourceAttributionUrl;
}
