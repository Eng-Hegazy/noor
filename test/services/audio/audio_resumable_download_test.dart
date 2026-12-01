import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/content_providers/audio_provider.dart';
import 'package:noor/services/audio/default_audio_provider.dart';

class MockDioAdapter implements HttpClientAdapter {
  MockDioAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late Dio dio;
  late DefaultAudioProvider provider;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('noor_audio_test_');
    dio = Dio();
    provider = DefaultAudioProvider(
      dio: dio,
      getBaseDirectory: () async => tempDir,
      clearedReciters: const [
        Reciter(
          id: 'husary',
          name: 'Husary (Test Mock)',
          nameArabic: 'الحصري (اختبار)',
          sourceName: 'Mock Test Feed',
          sourceAttributionUrl: 'https://example.com/mock',
        ),
      ],
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('DefaultAudioProvider - Resumable HTTP Range Downloads (WP-3.2)', () {
    test('fresh download writes .part and promotes to .mp3 upon completion', () async {
      final fakeData = Uint8List.fromList(List.generate(1024, (i) => i % 256));
      String? capturedRangeHeader;

      dio.httpClientAdapter = MockDioAdapter((options) async {
        capturedRangeHeader = options.headers['Range'] as String?;
        return ResponseBody(
          Stream.value(fakeData),
          200,
          headers: {
            'content-length': ['1024'],
          },
        );
      });

      final progressValues = <double>[];
      final path = await provider.downloadSurahAudio(
        reciterId: 'husary',
        surahNumber: 1,
        onProgress: (p) => progressValues.add(p),
      );

      expect(capturedRangeHeader, isNull);
      final finalFile = File(path);
      expect(await finalFile.exists(), isTrue);
      expect(await finalFile.length(), 1024);

      // Verify .part file was cleaned up on promotion
      final partFile = File('$path.part');
      expect(await partFile.exists(), isFalse);
      expect(progressValues.last, 1.0);
    });

    test('resumes download from existing byte offset using HTTP Range header', () async {
      // 1. Pre-create a partial .part file with 500 bytes
      final audioDir = Directory('${tempDir.path}/noor_audio/husary');
      await audioDir.create(recursive: true);
      final partFile = File('${audioDir.path}/001.mp3.part');
      await partFile.writeAsBytes(List.generate(500, (i) => 1), flush: true);

      // Remaining 524 bytes to complete a 1024-byte file
      final remainingData = Uint8List.fromList(List.generate(524, (i) => 2));
      String? capturedRangeHeader;

      dio.httpClientAdapter = MockDioAdapter((options) async {
        capturedRangeHeader = options.headers['Range'] as String?;
        return ResponseBody(
          Stream.value(remainingData),
          206, // Partial Content
          headers: {
            'content-range': ['bytes 500-1023/1024'],
            'content-length': ['524'],
          },
        );
      });

      final progressValues = <double>[];
      final path = await provider.downloadSurahAudio(
        reciterId: 'husary',
        surahNumber: 1,
        onProgress: (p) => progressValues.add(p),
      );

      // Verify Range header was set correctly with existing byte offset
      expect(capturedRangeHeader, 'bytes=500-');

      final finalFile = File(path);
      expect(await finalFile.exists(), isTrue);
      expect(await finalFile.length(), 1024);

      final bytes = await finalFile.readAsBytes();
      expect(bytes[0], 1); // from first partial chunk
      expect(bytes[499], 1);
      expect(bytes[500], 2); // from resumed chunk
      expect(bytes[1023], 2);
    });

    test('recovers from 416 Range Not Satisfiable by purging .part and restarting', () async {
      final audioDir = Directory('${tempDir.path}/noor_audio/husary');
      await audioDir.create(recursive: true);
      final partFile = File('${audioDir.path}/001.mp3.part');
      // Create corrupted part file
      await partFile.writeAsBytes(List.generate(2000, (i) => 9), flush: true);

      int requestCount = 0;
      final fullData = Uint8List.fromList(List.generate(1024, (i) => 5));

      dio.httpClientAdapter = MockDioAdapter((options) async {
        requestCount++;
        if (requestCount == 1) {
          // First attempt with invalid range returns 416
          return ResponseBody(
            const Stream.empty(),
            416,
            headers: {},
          );
        } else {
          // Second retry without invalid range succeeds with 200
          return ResponseBody(
            Stream.value(fullData),
            200,
            headers: {'content-length': ['1024']},
          );
        }
      });

      final path = await provider.downloadSurahAudio(
        reciterId: 'husary',
        surahNumber: 1,
      );

      expect(requestCount, 2);
      final finalFile = File(path);
      expect(await finalFile.exists(), isTrue);
      expect(await finalFile.length(), 1024);
    });

    test('deleteDownloadedAudio removes both final mp3 and partial .part files', () async {
      final audioDir = Directory('${tempDir.path}/noor_audio/husary');
      await audioDir.create(recursive: true);

      final finalFile = File('${audioDir.path}/001.mp3');
      final partFile = File('${audioDir.path}/001.mp3.part');
      await finalFile.writeAsString('audio content');
      await partFile.writeAsString('partial content');

      expect(await finalFile.exists(), isTrue);
      expect(await partFile.exists(), isTrue);

      await provider.deleteDownloadedAudio(
        reciterId: 'husary',
        surahNumber: 1,
      );

      expect(await finalFile.exists(), isFalse);
      expect(await partFile.exists(), isFalse);
    });
  });
}
