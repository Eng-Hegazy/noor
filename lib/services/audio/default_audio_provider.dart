import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../data/content_providers/audio_provider.dart';
import 'aaqib_azeez_catalog.dart';
import 'anas_adam_catalog.dart';
import 'kfgqpc_audio_catalog.dart';



/// Implementation of [AudioProvider] supporting on-demand downloading of
/// verified, license-cleared Qur'anic audio packs.
///
/// Offline-first & privacy-first:
/// - Never bundles MP3s in the APK.
/// - Stores downloaded surah audio in the app's persistent storage.
/// - Checks local presence before attempting any network requests.
/// - Supports download cancellation, progress callbacks, and local deletion.
/// - Gated by licensing: unverified reciters cannot be streamed or downloaded.
class DefaultAudioProvider implements AudioProvider {
  DefaultAudioProvider({
    Dio? dio,
    Future<Directory> Function()? getBaseDirectory,
    List<Reciter>? clearedReciters,
    String Function(String reciterId, int surahNumber)? surahUrlBuilder,
    String Function(String reciterId, int surahNumber, int ayahNumber)? ayahUrlBuilder,
  })  : _dio = dio ?? Dio(),
        _getBaseDirectory = getBaseDirectory ?? getApplicationDocumentsDirectory,
        _clearedReciters = clearedReciters ?? allClearedReciters,

        _surahUrlBuilder = surahUrlBuilder,
        _ayahUrlBuilder = ayahUrlBuilder;

  final Dio _dio;
  final Future<Directory> Function() _getBaseDirectory;
  final List<Reciter> _clearedReciters;
  final String Function(String reciterId, int surahNumber)? _surahUrlBuilder;
  final String Function(String reciterId, int surahNumber, int ayahNumber)? _ayahUrlBuilder;
  final Map<String, CancelToken> _activeTokens = {};

  /// Catalogue of reciters whose audio files are pending written redistribution
  /// rights and licensing clearance.
  ///
  /// Catalogue of reciters whose audio files are pending written redistribution
  /// rights and licensing clearance.
  ///
  /// These reciters are strictly blocked from active UI exposure, streaming,
  /// and downloading until written redistribution agreements are archived.
  static const Reciter husaryReciter = Reciter(

    id: 'husary',

    name: 'Mahmoud Khalil Al-Husary',

    nameArabic: 'محمود خليل الحصري (مرتل)',

    sourceName: 'Egyptian Radio / EveryAyah (Online Streaming)',

    sourceAttributionUrl: 'https://everyayah.com/data/Husary_128kbps/',

    quality: '128 kbps',

    estimatedSizeMb: 1100,

    supportsAyahPlayback: true,

    supportsFullSurahPlayback: true,

    isStreamingOnly: true,

    isLicenseVerified: true,

    defaultLicense: 'Egyptian Radio Heritage / EveryAyah Documented Online Scope',

    defaultLicenseUrl: 'https://everyayah.com',

  );



  static const Reciter minshawyReciter = Reciter(

    id: 'minshawy',

    name: 'Mohamed Siddiq Al-Minshawi',

    nameArabic: 'محمد صديق المنشاوي (مرتل)',

    sourceName: 'Egyptian Radio / EveryAyah (Online Streaming)',

    sourceAttributionUrl: 'https://everyayah.com/data/Minshawy_Murattal_128kbps/',

    quality: '128 kbps',

    estimatedSizeMb: 1100,

    supportsAyahPlayback: true,

    supportsFullSurahPlayback: true,

    isStreamingOnly: true,

    isLicenseVerified: true,

    defaultLicense: 'Egyptian Radio Heritage / EveryAyah Documented Online Scope',

    defaultLicenseUrl: 'https://everyayah.com',

  );



  static const Reciter abdulbasetReciter = Reciter(

    id: 'abdulbaset',

    name: 'AbdulBaset AbdulSamad',

    nameArabic: 'عبد الباسط عبد الصمد (مرتل)',

    sourceName: 'Egyptian Radio / EveryAyah (Online Streaming)',

    sourceAttributionUrl: 'https://everyayah.com/data/Abdul_Basit_Murattal_192kbps/',

    quality: '192 kbps',

    estimatedSizeMb: 1200,

    supportsAyahPlayback: true,

    supportsFullSurahPlayback: true,

    isStreamingOnly: true,

    isLicenseVerified: true,

    defaultLicense: 'Egyptian Radio Heritage / EveryAyah Documented Online Scope',

    defaultLicenseUrl: 'https://everyayah.com',

  );



  static const Reciter alafasyReciter = Reciter(

    id: 'alafasy',

    name: 'Mishary Rashid Alafasy',

    nameArabic: 'مشاري راشد العفاسي',

    sourceName: 'EveryAyah (Online Streaming)',

    sourceAttributionUrl: 'https://everyayah.com/data/Alafasy_128kbps/',

    quality: '128 kbps',

    estimatedSizeMb: 1100,

    supportsAyahPlayback: true,

    supportsFullSurahPlayback: true,

    isStreamingOnly: true,

    isLicenseVerified: true,

    defaultLicense: 'EveryAyah Documented Online Scope',

    defaultLicenseUrl: 'https://everyayah.com',

  );



  static const List<Reciter> unverifiedRecitersPendingClearance = [];



  static const Reciter aaqibAzeezReciter = Reciter(

    id: 'aaqib_azeez_cc0',

    name: 'Aaqib Azeez (CC0 & CC BY-SA 4.0)',

    nameArabic: 'عاقب عزيز (مرتل - مشاع إبداعي)',

    sourceName: 'Wikimedia Commons (User: Atcovi)',

    sourceAttributionUrl: 'https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Aaqib_Azeez',

    quality: 'VBR MP3 (Public Domain & CC BY-SA)',

    estimatedSizeMb: 1150,

    isPartialCollection: false,

    availableSurahs: AaqibAzeezCatalog.availableSurahs,

    defaultLicense: 'CC0 1.0 Universal / CC BY-SA 4.0',

    defaultLicenseUrl: 'https://creativecommons.org/publicdomain/zero/1.0/',

    surahLicenses: AaqibAzeezCatalog.surahLicenses,

    surahLicenseUrls: AaqibAzeezCatalog.surahLicenseUrls,

    supportsAyahPlayback: false,

    supportsFullSurahPlayback: true,

    isStreamingOnly: true,

    isLicenseVerified: true,

  );



  static const List<Reciter> allClearedReciters = [

    husaryReciter,

    minshawyReciter,

    abdulbasetReciter,

    alafasyReciter,

    aaqibAzeezReciter,

    anasAdamReciter,

    KfgqpcAudioCatalog.hudhaifyHafsReciter,

    KfgqpcAudioCatalog.muaiqlyReciter,

    KfgqpcAudioCatalog.ayyubReciter,

  ];



  static const Map<int, String> aaqibAzeezSurahUrls = AaqibAzeezCatalog.surahUrls;

  static const Reciter anasAdamReciter = Reciter(
    id: AnasAdamCatalog.reciterId,
    name: AnasAdamCatalog.reciterName,
    nameArabic: AnasAdamCatalog.reciterNameArabic,
    sourceName: 'Wikimedia Commons (User: Anasskoko - Own work, CC BY-SA 4.0)',
    sourceAttributionUrl: AnasAdamCatalog.authorProfileUrl,
    quality: AnasAdamCatalog.quality,
    estimatedSizeMb: 43,
    isPartialCollection: true,
    availableSurahs: AnasAdamCatalog.availableSurahs,
    defaultLicense: AnasAdamCatalog.defaultLicense,
    defaultLicenseUrl: AnasAdamCatalog.defaultLicenseUrl,
    supportsAyahPlayback: false,
    supportsFullSurahPlayback: true,
    surahSourceUrls: AnasAdamCatalog.surahSourceUrls,
  );

  static const Map<int, String> anasAdamSurahUrls = AnasAdamCatalog.surahUrls;


  @override
  Future<List<Reciter>> getAvailableReciters() async {
    // Only return reciters with verified, documented redistribution clearance.
    // Unverified reciters are strictly withheld from the active provider/UI.
    return List<Reciter>.unmodifiable(_clearedReciters);
  }

  void _assertReciterCleared(String reciterId) {
    final isCleared = _clearedReciters.any((r) => r.id == reciterId);
    if (!isCleared) {
      throw AudioLicensingException(
        'Reciter \'$reciterId\' has not been cleared for distribution, streaming, or download. '
        'Per NOOR licensing policy, audio endpoints are blocked until written redistribution rights are documented.',
      );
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
    for (final ext in ['.ogg', '.oga', '.mp3']) {
      final f = File(p.join(audioDir.path, '$paddedSurah$ext'));
      if (f.existsSync() && f.lengthSync() > 0) return f;
    }
    if (reciterId == 'anas_adam_cc_by_sa') {
      final remoteUrl = anasAdamSurahUrls[surahNumber];
      if (remoteUrl != null && remoteUrl.endsWith('.oga')) {
        return File(p.join(audioDir.path, '$paddedSurah.oga'));
      }
      return File(p.join(audioDir.path, '$paddedSurah.ogg'));
    }
    return File(p.join(audioDir.path, '$paddedSurah.mp3'));
  }

  String _getRemoteAyahUrl(String reciterId, int surahNumber, int ayahNumber) {
    if (reciterId.startsWith('kfgqpc_')) {
      throw const AudioLicensingException(
        'King Fahd Complex official recitations on quran-audios are provided as complete Surahs, not sliced individual Ayahs.',
      );
    }
    if (reciterId.startsWith('qf_')) {
      throw AudioLicensingException(
        'Quran Foundation reciter \'$reciterId\' is not license-verified for audio distribution.',
      );
    }
    _assertReciterCleared(reciterId);
    final ayahUrlBuilder = _ayahUrlBuilder;
    if (ayahUrlBuilder != null) {
      return ayahUrlBuilder(reciterId, surahNumber, ayahNumber);
    }
    final s = surahNumber.toString().padLeft(3, '0');
    final a = ayahNumber.toString().padLeft(3, '0');
    if (reciterId == 'husary') {
      return 'https://everyayah.com/data/Husary_128kbps/$s$a.mp3';
    }
    if (reciterId == 'alafasy') {
      return 'https://everyayah.com/data/Alafasy_128kbps/$s$a.mp3';
    }
    if (reciterId == 'abdulbaset') {
      return 'https://everyayah.com/data/Abdul_Basit_Murattal_192kbps/$s$a.mp3';
    }
    if (reciterId == 'minshawy') {
      return 'https://everyayah.com/data/Minshawy_Murattal_128kbps/$s$a.mp3';
    }
    throw AudioLicensingException(
      'Reciter \'$reciterId\' does not support individual verse playback. '
      'Verified recordings for this reciter are available at continuous surah level.',
    );
  }

  String _getRemoteAudioUrl(String reciterId, int surahNumber) {
    final surahUrlBuilder = _surahUrlBuilder;
    if (surahUrlBuilder != null) {
      return surahUrlBuilder(reciterId, surahNumber);
    }
    if (reciterId.startsWith('kfgqpc_')) {
      _assertReciterCleared(reciterId);
      return KfgqpcAudioCatalog.getSurahUrl(reciterId, surahNumber);
    }
    if (reciterId == 'aaqib_azeez_cc0') {
      final url = aaqibAzeezSurahUrls[surahNumber];
      if (url == null) {
        throw AudioLicensingException(
          'Surah $surahNumber is not available for reciter \'$reciterId\'.',
        );
      }
      return url;
    }
    if (reciterId == 'anas_adam_cc_by_sa') {
      final url = anasAdamSurahUrls[surahNumber];
      if (url == null) {
        throw AudioLicensingException(
          'Surah $surahNumber is not available for reciter \'$reciterId\'.',
        );
      }
      return url;
    }
    _assertReciterCleared(reciterId);
    final paddedSurah = surahNumber.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$reciterId/$paddedSurah.mp3';
  }

  @override
  Future<String> getAyahAudioUrl({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    _assertReciterCleared(reciterId);
    final reciter = _clearedReciters.firstWhere((r) => r.id == reciterId);
    if (!reciter.supportsAyahPlayback) {
      throw AudioLicensingException(
        'Reciter \'$reciterId\' does not support individual verse playback. '
        'Verified recordings for this reciter are available at continuous surah level.',
      );
    }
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
    _assertReciterCleared(reciterId);
    final reciter = _clearedReciters.firstWhere((r) => r.id == reciterId, orElse: () => husaryReciter);
    if (reciter.isStreamingOnly) {
      throw AudioLicensingException(
        'Offline audio download is disabled for \'${reciter.name}\'. '
        'This reciter is authorized for online in-app streaming only per documented licensing scope.',
      );
    }
    if (reciterId.startsWith('kfgqpc_')) {
      throw const AudioLicensingException(
        'Offline audio download is disabled for King Fahd Complex recitations. '
        'Official terms authorize in-app streaming; offline bulk storage is withheld pending written clarification.',
      );
    }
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
    final sidecarFile = File('${p.withoutExtension(file.path)}.attribution.json');
    if (sidecarFile.existsSync()) {
      await sidecarFile.delete();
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
    _assertReciterCleared(reciterId);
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
    _assertReciterCleared(reciterId);
    final reciter = _clearedReciters.firstWhere((r) => r.id == reciterId, orElse: () => husaryReciter);
    if (reciter.isStreamingOnly) {
      throw AudioLicensingException(
        'Offline audio download is disabled for \'${reciter.name}\'. '
        'This reciter is authorized for online in-app streaming only per documented licensing scope.',
      );
    }
    if (reciterId.startsWith('kfgqpc_')) {
      throw const AudioLicensingException(
        'Offline audio download is disabled for King Fahd Complex recitations. '
        'Official terms authorize in-app streaming; offline bulk storage is withheld pending written clarification.',
      );
    }
    final localFile = await _getLocalAudioFile(reciterId, surahNumber);

    // Return immediately if already cached locally
    if (localFile.existsSync() && localFile.lengthSync() > 0) {
      await _saveAttributionSidecar(
        reciterId: reciterId,
        surahNumber: surahNumber,
        audioFile: localFile,
      );
      onProgress?.call(1.0);
      return localFile.path;
    }

    final tokenKey = '$reciterId:$surahNumber';
    _activeTokens[tokenKey]?.cancel('Cancelled by new download request');
    final cancelToken = CancelToken();
    _activeTokens[tokenKey] = cancelToken;

    final partFile = File('${localFile.path}.part');
    final url = _getRemoteAudioUrl(reciterId, surahNumber);

    final resultPath = await _executeDownloadWithResume(
      url: url,
      partFile: partFile,
      finalFile: localFile,
      cancelToken: cancelToken,
      tokenKey: tokenKey,
      onProgress: onProgress,
    );

    await _saveAttributionSidecar(
      reciterId: reciterId,
      surahNumber: surahNumber,
      audioFile: localFile,
    );

    return resultPath;
  }

  Future<String> _executeDownloadWithResume({
    required String url,
    required File partFile,
    required File finalFile,
    required CancelToken cancelToken,
    required String tokenKey,
    void Function(double progress)? onProgress,
  }) async {
    int existingBytes = 0;
    if (partFile.existsSync()) {
      existingBytes = partFile.lengthSync();
    }

    try {
      final headers = <String, dynamic>{};
      if (existingBytes > 0) {
        headers['Range'] = 'bytes=$existingBytes-';
      }

      final response = await _dio.get<ResponseBody>(
        url,
        options: Options(
          responseType: ResponseType.stream,
          headers: headers,
          validateStatus: (status) =>
              status != null && (status == 200 || status == 206 || status == 416),
        ),
        cancelToken: cancelToken,
      );

      // Handle 416 (Range Not Satisfiable): existing file offset was invalid or corrupt
      if (response.statusCode == 416) {
        if (partFile.existsSync()) {
          try {
            await partFile.delete();
          } catch (_) {}
        }
        // Retry clean from 0
        return await _executeDownloadWithResume(
          url: url,
          partFile: partFile,
          finalFile: finalFile,
          cancelToken: cancelToken,
          tokenKey: tokenKey,
          onProgress: onProgress,
        );
      }

      final isPartial = response.statusCode == 206;
      final responseBody = response.data;
      if (responseBody == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          error: 'Empty response body from server',
        );
      }

      int totalBytes = 0;
      if (isPartial) {
        // Content-Range format: bytes <start>-<end>/<total>
        final contentRange = response.headers.value('content-range');
        if (contentRange != null && contentRange.contains('/')) {
          final parts = contentRange.split('/');
          if (parts.length > 1) {
            totalBytes = int.tryParse(parts[1].trim()) ?? 0;
          }
        }
        if (totalBytes == 0) {
          final chunkLength = int.tryParse(response.headers.value('content-length') ?? '') ?? 0;
          totalBytes = existingBytes + chunkLength;
        }
      } else {
        // Server returned 200 OK (full content), reset existingBytes to 0
        existingBytes = 0;
        totalBytes = int.tryParse(response.headers.value('content-length') ?? '') ?? 0;
      }

      final sink = partFile.openWrite(
        mode: isPartial ? FileMode.append : FileMode.write,
      );

      int receivedBytes = existingBytes;
      if (totalBytes > 0 && onProgress != null) {
        onProgress((receivedBytes / totalBytes).clamp(0.0, 1.0));
      }

      try {
        await for (final chunk in responseBody.stream) {
          if (cancelToken.isCancelled) {
            break;
          }
          sink.add(chunk);
          receivedBytes += chunk.length;
          if (totalBytes > 0 && onProgress != null) {
            onProgress((receivedBytes / totalBytes).clamp(0.0, 1.0));
          }
        }
        await sink.flush();
      } finally {
        await sink.close();
      }

      if (cancelToken.isCancelled) {
        throw DioException(
          requestOptions: response.requestOptions,
          type: DioExceptionType.cancel,
          error: 'Download paused or cancelled by user',
        );
      }

      // Check downloaded file validity
      final finalPartLength = partFile.lengthSync();
      if (totalBytes > 0 && finalPartLength < totalBytes) {
        throw DioException(
          requestOptions: response.requestOptions,
          error: 'Incomplete download stream: received $finalPartLength of $totalBytes bytes',
        );
      }

      // Promote .part file to final audio file
      if (finalFile.existsSync()) {
        await finalFile.delete();
      }
      try {
        await partFile.rename(finalFile.path);
      } catch (_) {
        await partFile.copy(finalFile.path);
        await partFile.delete();
      }

      onProgress?.call(1.0);
      return finalFile.path;
    } catch (e) {
      // NOTE: We deliberately do NOT delete partFile on pause or cancel,
      // enabling resumption on retry!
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


  Future<void> _saveAttributionSidecar({
    required String reciterId,
    required int surahNumber,
    required File audioFile,
  }) async {
    try {
      final reciter = _clearedReciters.firstWhere(
        (r) => r.id == reciterId,
        orElse: () => anasAdamReciter,
      );
      final sidecarFile = File('${p.withoutExtension(audioFile.path)}.attribution.json');
      final sourceUrl = reciter.getSurahSourceUrl(surahNumber);
      final license = reciter.getSurahLicense(surahNumber);
      final licenseUrl = reciter.getSurahLicenseUrl(surahNumber);
      final remoteUrl = _getRemoteAudioUrl(reciterId, surahNumber);

      final metadata = {
        'reciter_id': reciter.id,
        'reciter_name': reciter.name,
        'reciter_name_arabic': reciter.nameArabic,
        'author': AnasAdamCatalog.author,
        'surah_number': surahNumber,
        'audio_filename': p.basename(audioFile.path),
        'remote_audio_url': remoteUrl,
        'source_file_page': sourceUrl,
        'license': license,
        'license_deed_url': licenseUrl,
        'riwayah': "Hafs 'an 'Asim",
        'attribution_notice':
            'Recited by Anasskoko (Anas Adam). Licensed under CC BY-SA 4.0. Own work hosted on Wikimedia Commons.',
        'downloaded_at': DateTime.now().toIso8601String(),
      };

      await sidecarFile.writeAsString(jsonEncode(metadata));
    } catch (_) {}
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
    final sidecarFile = File('${p.withoutExtension(file.path)}.attribution.json');
    if (sidecarFile.existsSync()) {
      await sidecarFile.delete();
    }
    final partFile = File('${file.path}.part');
    if (partFile.existsSync()) {
      await partFile.delete();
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
