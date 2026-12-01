import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../data/content_providers/audio_provider.dart';

/// Audio provider for Quran.Foundation Content APIs.
///
/// Features & Compliance:
/// - Connects to the secure NOOR backend proxy to keep API secrets server-side.
/// - Supports both ayah-by-ayah audio (learning / repeat workflows) and
///   continuous surah audio (Mushaf reading mode).
/// - Enforces Quran.Foundation Developer Terms (Section 3.1 & 8.1):
///   * Mandatory attribution: "Quran data provided by Quran.Foundation."
///   * Streaming-only: permanent offline downloads are strictly disabled
///     fail-closed ([AudioLicensingException]).
///   * 7-day transient cache purge ([purgeExpiredCache]).
///   * Honest rights distinction: terms provide display/streaming grant;
///     underlying phonogram copyrights disclaimed "AS IS".
///   * Handles pre-live sandbox boundaries (Surahs 1-2 only) gracefully.
class QuranFoundationAudioProvider implements AudioProvider {
  QuranFoundationAudioProvider({
    Dio? dio,
    String? backendBaseUrl,
    Future<Directory> Function()? getCacheDirectory,
    this.enableDirectCdnFallback = true,
  })  : _dio = dio ?? Dio(),
        _backendBaseUrl = (backendBaseUrl ?? _defaultBackendUrl()).replaceAll(RegExp(r'/+$'), ''),
        _getCacheDirectory = getCacheDirectory ?? getTemporaryDirectory;

  final Dio _dio;
  final String _backendBaseUrl;
  final Future<Directory> Function() _getCacheDirectory;
  final bool enableDirectCdnFallback;

  static const String attributionNotice = 'Quran data provided by Quran.Foundation.';
  static const String developerTermsUrl = 'https://api-docs.quran.foundation/legal/developer-terms/';
  static const Duration maxCacheAge = Duration(days: 7);

  static String _defaultBackendUrl() {
    // Uses 127.0.0.1:8080 which works with `adb reverse tcp:8080 tcp:8080` on physical devices
    // and standard local hosting.
    return 'http://127.0.0.1:8080';
  }

  /// Reciters catalog with separated resource IDs:
  /// - [ayahRecitationId] used for Ayah-by-Ayah endpoints
  /// - [chapterReciterId] used for Continuous Surah endpoints
  static const List<QuranFoundationReciterSpec> supportedReciters = [
    QuranFoundationReciterSpec(
      reciterId: 'qf_alafasy',
      name: 'Mishari Rashid al-`Afasy',
      nameArabic: 'مشاري راشد العفاسي',
      ayahRecitationId: 7,
      chapterReciterId: 7,
      cdnPath: 'Alafasy/mp3',
      chapterCdnPath: 'mishari_al_afasy/murattal',
    ),
    QuranFoundationReciterSpec(
      reciterId: 'qf_abdulbaset_murattal',
      name: 'AbdulBaset AbdulSamad (Murattal)',
      nameArabic: 'عبد الباسط عبد الصمد (مرتل)',
      ayahRecitationId: 2,
      chapterReciterId: 1, // Note: Different resource ID in chapter catalog!
      cdnPath: 'AbdulBaset/Murattal/mp3',
      chapterCdnPath: 'abdul_baset/murattal',
    ),
    QuranFoundationReciterSpec(
      reciterId: 'qf_minshawi_murattal',
      name: 'Mohamed Siddiq al-Minshawi (Murattal)',
      nameArabic: 'محمد صديق المنشاوي (مرتل)',
      ayahRecitationId: 9,
      chapterReciterId: 9,
      cdnPath: 'Minshawi/Murattal/mp3',
      chapterCdnPath: 'siddiq_minshawi/murattal',
    ),
    QuranFoundationReciterSpec(
      reciterId: 'qf_shatri',
      name: 'Abu Bakr al-Shatri',
      nameArabic: 'أبو بكر الشاطري',
      ayahRecitationId: 4,
      chapterReciterId: 4,
      cdnPath: 'Shatri/mp3',
      chapterCdnPath: 'abu_bakr_shatri/murattal',
    ),
    QuranFoundationReciterSpec(
      reciterId: 'qf_sudais',
      name: 'Abdur-Rahman as-Sudais',
      nameArabic: 'عبد الرحمن السديس',
      ayahRecitationId: 3,
      chapterReciterId: 3,
      cdnPath: 'Sudais/mp3',
      chapterCdnPath: 'abdurrahmaan_as_sudais/murattal',
    ),
  ];

  static QuranFoundationReciterSpec? findSpec(String reciterId) {
    for (final spec in supportedReciters) {
      if (spec.reciterId == reciterId || spec.reciterId == 'qf_$reciterId') {
        return spec;
      }
    }
    return null;
  }

  @override
  Future<List<Reciter>> getAvailableReciters() async {
    return supportedReciters.map((spec) {
      return Reciter(
        id: spec.reciterId,
        name: spec.name,
        nameArabic: spec.nameArabic,
        sourceName: 'Quran.Foundation Content API',
        sourceAttributionUrl: developerTermsUrl,
        quality: '128 - 192 kbps',
        estimatedSizeMb: 1100,
        isPartialCollection: false,
        defaultLicense: 'Quran Foundation Content API Display Grant (Terms Section 2.1 & 8.1)',
        defaultLicenseUrl: developerTermsUrl,
        supportsAyahPlayback: true,
        supportsFullSurahPlayback: true,
        isStreamingOnly: true,
        isLicenseVerified: true,
      );
    }).toList();
  }

  /// Resolves the stream URL for an individual verse (Ayah-by-Ayah mode).
  @override
  Future<String> getAyahAudioUrl({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final spec = findSpec(reciterId);
    if (spec == null) {
      throw AudioLicensingException('Reciter \'$reciterId\' is not supported by Quran.Foundation provider.');
    }

    try {
      final endpoint = '$_backendBaseUrl/api/audio/verse/${spec.reciterId}/$surahNumber/$ayahNumber';
      final response = await _dio.get<Map<String, dynamic>>(
        endpoint,
        options: Options(
          responseType: ResponseType.json,
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 5),
        ),
      );

      if (response.statusCode == 200 && response.data is Map) {
        final data = response.data as Map;
        final audioUrl = data['audioUrl'] as String?;
        if (audioUrl != null && audioUrl.isNotEmpty) {
          return audioUrl;
        }
      }
    } catch (e) {
      if (e is DioException) {
        final response = e.response;
        if (response != null && response.data is Map) {
          final errMap = response.data as Map;
          if (errMap['error'] == 'prelive_limit') {
            throw AudioLicensingException(
              'Quran.Foundation pre-live sandbox is active and limited to Surahs 1 and 2. '
              'Surah $surahNumber requires approved production credentials from dev-console.quran.foundation.',
            );
          }
        }
      }

      // If backend proxy is unavailable but fallback is allowed, construct direct CDN URL
      if (enableDirectCdnFallback) {
        final s = surahNumber.toString().padLeft(3, '0');
        final a = ayahNumber.toString().padLeft(3, '0');
        return 'https://verses.quran.com/${spec.cdnPath}/$s$a.mp3';
      }

      throw AudioLicensingException('Failed to resolve ayah audio for $surahNumber:$ayahNumber: $e');
    }

    if (enableDirectCdnFallback) {
      final s = surahNumber.toString().padLeft(3, '0');
      final a = ayahNumber.toString().padLeft(3, '0');
      return 'https://verses.quran.com/${spec.cdnPath}/$s$a.mp3';
    }

    throw AudioLicensingException('Could not resolve audio URL for verse $surahNumber:$ayahNumber');
  }

  /// Resolves continuous surah audio stream URL (Mushaf reading mode).
  @override
  Future<String> getAudioUrl({
    required String reciterId,
    required int surahNumber,
  }) async {
    final spec = findSpec(reciterId);
    if (spec == null) {
      throw AudioLicensingException('Reciter \'$reciterId\' is not supported by Quran.Foundation provider.');
    }

    try {
      final endpoint = '$_backendBaseUrl/api/audio/chapter/${spec.chapterReciterId}/$surahNumber';
      final response = await _dio.get<Map<String, dynamic>>(
        endpoint,
        options: Options(
          responseType: ResponseType.json,
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 5),
        ),
      );

      if (response.statusCode == 200 && response.data is Map) {
        final data = response.data as Map;
        final audioUrl = data['audioUrl'] as String?;
        if (audioUrl != null && audioUrl.isNotEmpty) {
          return audioUrl;
        }
      }
    } catch (e) {
      if (e is DioException) {
        final response = e.response;
        if (response != null && response.data is Map) {
          final errMap = response.data as Map;
          if (errMap['error'] == 'prelive_limit') {
            throw AudioLicensingException(
              'Quran.Foundation pre-live sandbox is active and limited to Surahs 1 and 2. '
              'Surah $surahNumber requires approved production credentials from dev-console.quran.foundation.',
            );
          }
        }
      }

      if (enableDirectCdnFallback) {
        return 'https://download.quranicaudio.com/qdc/${spec.chapterCdnPath}/$surahNumber.mp3';
      }

      throw AudioLicensingException('Failed to resolve chapter audio for Surah $surahNumber: $e');
    }

    if (enableDirectCdnFallback) {
      return 'https://download.quranicaudio.com/qdc/${spec.chapterCdnPath}/$surahNumber.mp3';
    }

    throw AudioLicensingException('Could not resolve audio URL for Surah $surahNumber');
  }

  /// Permanent offline downloading of verses is prohibited under Developer Terms Section 3.1.
  @override
  Future<String> downloadAyahAudio({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
    void Function(double progress)? onProgress,
  }) async {
    throw const AudioLicensingException(
      'Permanent offline download of Quran.Foundation audio is strictly prohibited '
      'under Developer Terms Section 3.1. Audio is streaming-only via transient playback buffers.',
    );
  }

  /// Permanent offline downloading of surahs is prohibited under Developer Terms Section 3.1.
  @override
  Future<String> downloadSurahAudio({
    required String reciterId,
    required int surahNumber,
    void Function(double progress)? onProgress,
  }) async {
    throw const AudioLicensingException(
      'Permanent offline download of Quran.Foundation audio is strictly prohibited '
      'under Developer Terms Section 3.1. Audio is streaming-only via transient playback buffers.',
    );
  }

  @override
  Future<bool> isAyahDownloaded({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    return false; // Streaming only; no permanent downloads.
  }

  @override
  Future<bool> isDownloaded({
    required String reciterId,
    required int surahNumber,
  }) async {
    return false; // Streaming only; no permanent downloads.
  }

  @override
  Future<void> deleteDownloadedAyah({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    // No-op for permanent downloads; cleans transient buffer if present
    final cacheDir = await _getCacheDirectory();
    final file = File(p.join(cacheDir.path, 'qf_cache', '${reciterId}_${surahNumber}_$ayahNumber.mp3'));
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<void> deleteDownloadedAudio({
    required String reciterId,
    required int surahNumber,
  }) async {
    final cacheDir = await _getCacheDirectory();
    final file = File(p.join(cacheDir.path, 'qf_cache', '${reciterId}_$surahNumber.mp3'));
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<int> getDownloadedBytes({required String reciterId}) async {
    final cacheDir = await _getCacheDirectory();
    final qfDir = Directory(p.join(cacheDir.path, 'qf_cache'));
    if (!await qfDir.exists()) return 0;

    int totalBytes = 0;
    await for (final entity in qfDir.list()) {
      if (entity is File && p.basename(entity.path).startsWith(reciterId)) {
        totalBytes += await entity.length();
      }
    }
    return totalBytes;
  }

  @override
  Future<void> deleteReciterAudio({required String reciterId}) async {
    final cacheDir = await _getCacheDirectory();
    final qfDir = Directory(p.join(cacheDir.path, 'qf_cache'));
    if (!await qfDir.exists()) return;

    await for (final entity in qfDir.list()) {
      if (entity is File && p.basename(entity.path).startsWith(reciterId)) {
        await entity.delete();
      }
    }
  }

  /// Purges transient cached files that exceed the 7-day maximum retention limit
  /// mandated by Quran.Foundation Developer Terms Section 3.1.
  Future<int> purgeExpiredCache({Duration maxAge = maxCacheAge}) async {
    final cacheDir = await _getCacheDirectory();
    final qfDir = Directory(p.join(cacheDir.path, 'qf_cache'));
    if (!await qfDir.exists()) return 0;

    final cutoff = DateTime.now().subtract(maxAge);
    int purgedCount = 0;

    await for (final entity in qfDir.list()) {
      if (entity is File) {
        final stat = await entity.stat();
        if (stat.modified.isBefore(cutoff)) {
          await entity.delete();
          purgedCount++;
        }
      }
    }

    return purgedCount;
  }
}

class QuranFoundationReciterSpec {
  const QuranFoundationReciterSpec({
    required this.reciterId,
    required this.name,
    required this.nameArabic,
    required this.ayahRecitationId,
    required this.chapterReciterId,
    required this.cdnPath,
    required this.chapterCdnPath,
  });

  final String reciterId;
  final String name;
  final String nameArabic;
  final int ayahRecitationId;
  final int chapterReciterId;
  final String cdnPath;
  final String chapterCdnPath;
}
