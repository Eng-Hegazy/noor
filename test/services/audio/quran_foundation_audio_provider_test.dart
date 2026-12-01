import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/content_providers/audio_provider.dart';
import 'package:noor/services/audio/quran_foundation_audio_provider.dart';

void main() {
  group('QuranFoundationAudioProvider Tests', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('qf_test_cache_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('getAvailableReciters returns streaming-only reciters with dual playback support', () async {
      final provider = QuranFoundationAudioProvider(
        getCacheDirectory: () async => tempDir,
      );

      final reciters = await provider.getAvailableReciters();
      expect(reciters, isNotEmpty);

      for (final reciter in reciters) {
        expect(reciter.isStreamingOnly, isTrue);
        expect(reciter.supportsAyahPlayback, isTrue);
        expect(reciter.supportsFullSurahPlayback, isTrue);
        expect(reciter.sourceAttributionUrl, contains('developer-terms'));
      }
    });

    test('Verifies resource ID separation (Ayah vs Chapter reciter IDs)', () {
      final abdulbaset = QuranFoundationAudioProvider.findSpec('qf_abdulbaset_murattal');
      expect(abdulbaset, isNotNull);
      expect(abdulbaset!.ayahRecitationId, equals(2));
      expect(abdulbaset.chapterReciterId, equals(1));
      expect(abdulbaset.ayahRecitationId, isNot(equals(abdulbaset.chapterReciterId)));

      final alafasy = QuranFoundationAudioProvider.findSpec('qf_alafasy');
      expect(alafasy, isNotNull);
      expect(alafasy!.ayahRecitationId, equals(7));
      expect(alafasy.chapterReciterId, equals(7));
    });

    test('getAyahAudioUrl resolves proxy URL when available', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path.contains('/api/audio/verse/qf_alafasy/1/1')) {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'verseKey': '1:1',
                    'audioUrl': 'https://verses.quran.com/Alafasy/mp3/001001.mp3',
                    'attribution': 'Quran data provided by Quran.Foundation.',
                  },
                ),
              );
            }
            return handler.next(options);
          },
        ),
      );

      final provider = QuranFoundationAudioProvider(
        dio: dio,
        backendBaseUrl: 'http://test-proxy:8080',
        getCacheDirectory: () async => tempDir,
        enableDirectCdnFallback: false,
      );

      final url = await provider.getAyahAudioUrl(
        reciterId: 'qf_alafasy',
        surahNumber: 1,
        ayahNumber: 1,
      );

      expect(url, equals('https://verses.quran.com/Alafasy/mp3/001001.mp3'));
    });

    test('getAyahAudioUrl throws informative exception on prelive limit error', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path.contains('/api/audio/verse/qf_alafasy/3/1')) {
              return handler.reject(
                DioException(
                  requestOptions: options,
                  response: Response(
                    requestOptions: options,
                    statusCode: 422,
                    data: {
                      'error': 'prelive_limit',
                      'message': 'Sandbox limited to Surahs 1-2',
                    },
                  ),
                ),
              );
            }
            return handler.next(options);
          },
        ),
      );

      final provider = QuranFoundationAudioProvider(
        dio: dio,
        backendBaseUrl: 'http://test-proxy:8080',
        getCacheDirectory: () async => tempDir,
        enableDirectCdnFallback: false,
      );

      expect(
        () => provider.getAyahAudioUrl(
          reciterId: 'qf_alafasy',
          surahNumber: 3,
          ayahNumber: 1,
        ),
        throwsA(
          isA<AudioLicensingException>().having(
            (e) => e.toString(),
            'message',
            contains('pre-live sandbox is active'),
          ),
        ),
      );
    });

    test('getAudioUrl resolves continuous surah audio URL for Mushaf reading mode', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            // Note: AbdulBaset chapterReciterId is 1
            if (options.path.contains('/api/audio/chapter/1/1')) {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'chapterId': 1,
                    'audioUrl': 'https://download.quranicaudio.com/quran/abdulbaset_murattal/001.mp3',
                    'attribution': 'Quran data provided by Quran.Foundation.',
                  },
                ),
              );
            }
            return handler.next(options);
          },
        ),
      );

      final provider = QuranFoundationAudioProvider(
        dio: dio,
        backendBaseUrl: 'http://test-proxy:8080',
        getCacheDirectory: () async => tempDir,
        enableDirectCdnFallback: false,
      );

      final url = await provider.getAudioUrl(
        reciterId: 'qf_abdulbaset_murattal',
        surahNumber: 1,
      );

      expect(url, equals('https://download.quranicaudio.com/quran/abdulbaset_murattal/001.mp3'));
    });

    test('getAyahAudioUrl falls back to CDN when enabled and proxy fails', () async {
      final dio = Dio(); // Real dio without endpoints will fail to connect
      final provider = QuranFoundationAudioProvider(
        dio: dio,
        backendBaseUrl: 'http://127.0.0.1:9999', // Non-existent port
        getCacheDirectory: () async => tempDir,
        enableDirectCdnFallback: true,
      );

      final url = await provider.getAyahAudioUrl(
        reciterId: 'qf_alafasy',
        surahNumber: 2,
        ayahNumber: 255,
      );

      expect(url, equals('https://verses.quran.com/Alafasy/mp3/002255.mp3'));
    });

    test('download methods fail-closed under Developer Terms Section 3.1', () async {
      final provider = QuranFoundationAudioProvider(
        getCacheDirectory: () async => tempDir,
      );

      expect(
        () => provider.downloadAyahAudio(reciterId: 'qf_alafasy', surahNumber: 1, ayahNumber: 1),
        throwsA(isA<AudioLicensingException>()),
      );

      expect(
        () => provider.downloadSurahAudio(reciterId: 'qf_alafasy', surahNumber: 1),
        throwsA(isA<AudioLicensingException>()),
      );

      expect(await provider.isDownloaded(reciterId: 'qf_alafasy', surahNumber: 1), isFalse);
      expect(await provider.isAyahDownloaded(reciterId: 'qf_alafasy', surahNumber: 1, ayahNumber: 1), isFalse);
    });

    test('purgeExpiredCache purges files older than 7 days (604,800s)', () async {
      final provider = QuranFoundationAudioProvider(
        getCacheDirectory: () async => tempDir,
      );

      final qfDir = Directory('${tempDir.path}/qf_cache');
      await qfDir.create(recursive: true);

      // Create a fresh file (1 hour old)
      final freshFile = File('${qfDir.path}/fresh.mp3');
      await freshFile.writeAsString('fresh audio buffer');

      // Create an expired file (8 days old)
      final expiredFile = File('${qfDir.path}/expired.mp3');
      await expiredFile.writeAsString('expired audio buffer');
      final eightDaysAgo = DateTime.now().subtract(const Duration(days: 8));
      await expiredFile.setLastModified(eightDaysAgo);

      final purgedCount = await provider.purgeExpiredCache();
      expect(purgedCount, equals(1));
      expect(await freshFile.exists(), isTrue);
      expect(await expiredFile.exists(), isFalse);
    });
  });
}
