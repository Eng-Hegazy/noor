/// Exception thrown when audio streaming or download is requested for a reciter
/// whose redistribution rights have not been documented and cleared.
class AudioLicensingException implements Exception {
  const AudioLicensingException(this.message);
  final String message;

  @override
  String toString() => 'AudioLicensingException: $message';
}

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
    this.isPartialCollection = false,
    this.availableSurahs,
    this.defaultLicense = 'Unspecified',
    this.defaultLicenseUrl = '',
    this.surahLicenses,
    this.surahLicenseUrls,
    this.surahSourceUrls,
    this.supportsAyahPlayback = false,
    this.supportsFullSurahPlayback = true,
    this.isStreamingOnly = false,
    this.isLicenseVerified = true,
  });

  final String id;
  final String name;
  final String nameArabic;

  /// e.g. 'King Fahd Glorious Qur\'an Printing Complex' / 'Egyptian Radio'
  final String sourceName;
  final String sourceAttributionUrl;
  final String quality;
  final int estimatedSizeMb;
  final bool isPartialCollection;
  final List<int>? availableSurahs;

  /// Default license applied to recordings when not overridden per-surah.
  final String defaultLicense;

  /// Direct URL to the default license deed.
  final String defaultLicenseUrl;

  /// File-by-file license mapping for mixed collections (e.g. {1: 'CC0 1.0', 78: 'CC BY-SA 4.0'}).
  final Map<int, String>? surahLicenses;

  /// File-by-file license deed URL mapping (e.g. {1: 'https://creativecommons.org/publicdomain/zero/1.0/'}).
  final Map<int, String>? surahLicenseUrls;

  /// File-by-file canonical source page URL mapping (e.g. {1: 'https://commons.wikimedia.org/wiki/File:...'}).
  final Map<int, String>? surahSourceUrls;

  /// Whether this reciter provides genuine individual ayah recordings or verified timestamps.
  final bool supportsAyahPlayback;

  /// Whether this reciter provides complete full-surah audio recordings.
  final bool supportsFullSurahPlayback;

  /// Whether this reciter is restricted to transient streaming/playback only
  /// (e.g. under API developer terms where persistent caching is capped at 7 days
  /// and permanent offline download is prohibited).
  final bool isStreamingOnly;

  /// Whether this reciter has documented, verified copyright/license clearance
  /// from the copyright owner (e.g. Creative Commons deed or written license).
  /// If false, this recording is not license-verified and uses unverified upstream rights.
  final bool isLicenseVerified;

  /// Resolves the exact verified license name for a specific surah.
  String getSurahLicense(int surahNumber) {
    if (surahLicenses != null && surahLicenses!.containsKey(surahNumber)) {
      return surahLicenses![surahNumber]!;
    }
    return defaultLicense;
  }

  /// Resolves the exact verified license deed URL for a specific surah.
  String getSurahLicenseUrl(int surahNumber) {
    if (surahLicenseUrls != null && surahLicenseUrls!.containsKey(surahNumber)) {
      return surahLicenseUrls![surahNumber]!;
    }
    return defaultLicenseUrl;
  }

  /// Resolves the exact verified canonical source page URL for a specific surah.
  String getSurahSourceUrl(int surahNumber) {
    if (surahSourceUrls != null && surahSourceUrls!.containsKey(surahNumber)) {
      return surahSourceUrls![surahNumber]!;
    }
    return sourceAttributionUrl;
  }
}

