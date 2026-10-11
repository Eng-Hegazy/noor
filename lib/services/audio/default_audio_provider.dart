import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../data/content_providers/audio_provider.dart';

/// Implementation of [AudioProvider] supporting on-demand downloading of
/// verified, license-cleared Qur'anic audio packs.
///
/// Offline-first & privacy-first:
/// - Never bundles MP3s in the APK.
/// - Stores downloaded surah audio in the app's persistent storage.
/// - Checks local presence before attempting any network requests.
/// - Supports download cancellation, progress callbacks, and local deletion.
class DefaultAudioProvider implements AudioProvider {
  DefaultAudioProvider({
    Dio? dio,
    Future<Directory> Function()? getBaseDirectory,
  })  : _dio = dio ?? Dio(),
        _getBaseDirectory = getBaseDirectory ?? getApplicationDocumentsDirectory;

  final Dio _dio;
  final Future<Directory> Function() _getBaseDirectory;
  final Map<String, CancelToken> _activeTokens = {};

  static const List<Reciter> _verifiedReciters = [
    Reciter(
      id: 'husary',
      name: 'Mahmoud Khalil Al-Husary',
      nameArabic: 'محمود خليل الحصري (مرتل)',
      sourceName: 'Egyptian Radio / EveryAyah Open Islamic Heritage',
      sourceAttributionUrl: 'https://everyayah.com/data/Husary_128kbps/',
      quality: '128 kbps',
      estimatedSizeMb: 1100,
    ),
    Reciter(
      id: 'alafasy',
      name: 'Mishary Rashid Alafasy',
      nameArabic: 'مشاري راشد العفاسي',
      sourceName: 'EveryAyah Open Islamic Heritage',
      sourceAttributionUrl: 'https://everyayah.com/data/Alafasy_128kbps/',
      quality: '128 kbps',
      estimatedSizeMb: 1250,
    ),
    Reciter(
      id: 'abdulbaset',
      name: 'AbdulBaset AbdulSamad',
      nameArabic: 'عبد الباسط عبد الصمد (مرتل)',
      sourceName: 'Egyptian Radio / EveryAyah Open Islamic Heritage',
      sourceAttributionUrl: 'https://everyayah.com/data/Abdul_Basit_Murattal_192kbps/',
      quality: '192 kbps',
      estimatedSizeMb: 1400,
    ),
    Reciter(
      id: 'minshawy',
      name: 'Mohamed Siddiq Al-Minshawi',
      nameArabic: 'محمد صديق المنشاوي (مرتل)',
      sourceName: 'Egyptian Radio / EveryAyah Open Islamic Heritage',
      sourceAttributionUrl: 'https://everyayah.com/data/Minshawy_Murattal_128kbps/',
      quality: '128 kbps',
      estimatedSizeMb: 1150,
    ),
  ];

  @override
  Future<List<Reciter>> getAvailableReciters() async {
    return _verifiedReciters;
  }

  String _getReciterAyahFolder(String reciterId) {
    switch (reciterId) {
      case 'alafasy':
        return 'Alafasy_128kbps';
      case 'abdulbaset':
        return 'Abdul_Basit_Murattal_192kbps';
      case 'minshawy':
        return 'Minshawy_Murattal_128kbps';
      case 'husary':
      default:
        return 'Husary_128kbps';
    }
  }

  Future<File> _getLocalAyahFile(String reciterId, int surahNumber, int ayahNumber) async {
    final baseDir = await _getBaseDirectory();
    final audioDir = Directory(p.join(baseDir.path, 'noor_audio', reciterId));
    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
    }
    final s = surahNumber.toString().padLeft(3, '0');
    final a = ayahNumber.toString().padLeft(3, '0');
    return File(p.join(audioDir.path, '${s}_$a.mp3'));
  }

  Future<File> _getLocalAudioFile(String reciterId, int surahNumber) async {
    final baseDir = await _getBaseDirectory();
    final audioDir = Directory(p.join(baseDir.path, 'noor_audio', reciterId));
    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
    }
    final paddedSurah = surahNumber.toString().padLeft(3, '0');
    return File(p.join(audioDir.path, '$paddedSurah.mp3'));
  }

  String _getRemoteAyahUrl(String reciterId, int surahNumber, int ayahNumber) {
    final folder = _getReciterAyahFolder(reciterId);
    final s = surahNumber.toString().padLeft(3, '0');
    final a = ayahNumber.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$folder/$s$a.mp3';
  }

  String _getRemoteAudioUrl(String reciterId, int surahNumber) {
    final paddedSurah = surahNumber.toString().padLeft(3, '0');
    switch (reciterId) {
      case 'alafasy':
        return 'https://server8.mp3quran.net/afs/$paddedSurah.mp3';
      case 'abdulbaset':
        return 'https://server7.mp3quran.net/basit/$paddedSurah.mp3';
      case 'minshawy':
        return 'https://server10.mp3quran.net/minsh/$paddedSurah.mp3';
      case 'husary':
      default:
        return 'https://server13.mp3quran.net/husr/$paddedSurah.mp3';
    }
  }

  @override
  Future<String> getAyahAudioUrl({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final localFile = await _getLocalAyahFile(reciterId, surahNumber, ayahNumber);
    if (localFile.existsSync() && localFile.lengthSync() > 0) {
      return localFile.path;
    }
    return _getRemoteAyahUrl(reciterId, surahNumber, ayahNumber);
  }

  @override
  Future<bool> isAyahDownloaded({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final file = await _getLocalAyahFile(reciterId, surahNumber, ayahNumber);
    return file.existsSync() && file.lengthSync() > 0;
  }

  @override
  Future<String> downloadAyahAudio({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
    void Function(double progress)? onProgress,
  }) async {
    final localFile = await _getLocalAyahFile(reciterId, surahNumber, ayahNumber);
    if (localFile.existsSync() && localFile.lengthSync() > 0) {
      onProgress?.call(1.0);
      return localFile.path;
    }

    final tokenKey = '$reciterId:${surahNumber}_$ayahNumber';
    _activeTokens[tokenKey]?.cancel('Cancelled by new download request');
    final cancelToken = CancelToken();
    _activeTokens[tokenKey] = cancelToken;

    final tempFile = File('${localFile.path}.tmp');
    final url = _getRemoteAyahUrl(reciterId, surahNumber, ayahNumber);

    try {
      await _dio.download(
        url,
        tempFile.path,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          if (total > 0 && onProgress != null) {
            final progress = (received / total).clamp(0.0, 1.0);
            onProgress(progress);
          }
        },
      );

      if (tempFile.existsSync() && tempFile.lengthSync() > 0) {
        if (localFile.existsSync()) {
          await localFile.delete();
        }
        await tempFile.rename(localFile.path);
      }

      onProgress?.call(1.0);
      return localFile.path;
    } catch (e) {
      if (tempFile.existsSync()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
      rethrow;
    } finally {
      _activeTokens.remove(tokenKey);
    }
  }

  @override
  Future<void> deleteDownloadedAyah({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final tokenKey = '$reciterId:${surahNumber}_$ayahNumber';
    _activeTokens[tokenKey]?.cancel('Cancelled by user');
    _activeTokens.remove(tokenKey);

    final file = await _getLocalAyahFile(reciterId, surahNumber, ayahNumber);
    if (file.existsSync()) {
      await file.delete();
    }
    final tempFile = File('${file.path}.tmp');
    if (tempFile.existsSync()) {
      await tempFile.delete();
    }
  }

  @override
  Future<bool> isDownloaded({
    required String reciterId,
    required int surahNumber,
  }) async {
    final file = await _getLocalAudioFile(reciterId, surahNumber);
    return file.existsSync() && file.lengthSync() > 0;
  }

  @override
  Future<String> getAudioUrl({
    required String reciterId,
    required int surahNumber,
  }) async {
    final localFile = await _getLocalAudioFile(reciterId, surahNumber);
    if (localFile.existsSync() && localFile.lengthSync() > 0) {
      return localFile.path;
    }
    return _getRemoteAudioUrl(reciterId, surahNumber);
  }

  @override
  Future<String> downloadSurahAudio({
    required String reciterId,
    required int surahNumber,
    void Function(double progress)? onProgress,
  }) async {
    final localFile = await _getLocalAudioFile(reciterId, surahNumber);

    // Return immediately if already cached locally
    if (localFile.existsSync() && localFile.lengthSync() > 0) {
      onProgress?.call(1.0);
      return localFile.path;
    }

    final tokenKey = '$reciterId:$surahNumber';
    _activeTokens[tokenKey]?.cancel('Cancelled by new download request');
    final cancelToken = CancelToken();
    _activeTokens[tokenKey] = cancelToken;

    final tempFile = File('${localFile.path}.tmp');
    final url = _getRemoteAudioUrl(reciterId, surahNumber);

    try {
      await _dio.download(
        url,
        tempFile.path,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          if (total > 0 && onProgress != null) {
            final progress = (received / total).clamp(0.0, 1.0);
            onProgress(progress);
          }
        },
      );

      // Atomically move tmp file to target file
      if (tempFile.existsSync() && tempFile.lengthSync() > 0) {
        if (localFile.existsSync()) {
          await localFile.delete();
        }
        await tempFile.rename(localFile.path);
      }

      onProgress?.call(1.0);
      return localFile.path;
    } catch (e) {
      if (tempFile.existsSync()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
      rethrow;
    } finally {
      _activeTokens.remove(tokenKey);
    }
  }

  void cancelDownload({
    required String reciterId,
    required int surahNumber,
  }) {
    final tokenKey = '$reciterId:$surahNumber';
    _activeTokens[tokenKey]?.cancel('Cancelled by user');
    _activeTokens.remove(tokenKey);
  }

  @override
  Future<void> deleteDownloadedAudio({
    required String reciterId,
    required int surahNumber,
  }) async {
    cancelDownload(reciterId: reciterId, surahNumber: surahNumber);
    final file = await _getLocalAudioFile(reciterId, surahNumber);
    if (file.existsSync()) {
      await file.delete();
    }
    final tempFile = File('${file.path}.tmp');
    if (tempFile.existsSync()) {
      await tempFile.delete();
    }
  }

  @override
  Future<int> getDownloadedBytes({required String reciterId}) async {
    final baseDir = await _getBaseDirectory();
    final audioDir = Directory(p.join(baseDir.path, 'noor_audio', reciterId));
    if (!await audioDir.exists()) return 0;

    int total = 0;
    try {
      final files = audioDir.listSync(recursive: true);
      for (final f in files) {
        if (f is File && f.existsSync()) {
          total += f.lengthSync();
        }
      }
    } catch (_) {}
    return total;
  }

  @override
  Future<void> deleteReciterAudio({required String reciterId}) async {
    final baseDir = await _getBaseDirectory();
    final audioDir = Directory(p.join(baseDir.path, 'noor_audio', reciterId));
    if (await audioDir.exists()) {
      await audioDir.delete(recursive: true);
    }
  }
}
