import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/content_providers/audio_provider.dart';
import 'package:noor/services/audio/audio_download_queue_manager.dart';
import 'package:noor/services/audio/default_audio_provider.dart';

class FakeAudioProvider implements AudioProvider {
  final Map<String, int> mockStorage = {
    'husary': 25 * 1024 * 1024, // 25 MB
    'alafasy': 10 * 1024 * 1024, // 10 MB
  };

  final List<String> downloadedKeys = [];
  final List<String> deletedKeys = [];
  bool simulateSlowDownload = false;
  Completer<void>? slowDownloadCompleter;

  @override
  Future<List<Reciter>> getAvailableReciters() async {
    return const [
      Reciter(
        id: 'husary',
        name: 'Mahmoud Khalil Al-Husary',
        nameArabic: 'محمود خليل الحصري',
        sourceName: 'Egyptian Radio',
        sourceAttributionUrl: 'https://everyayah.com',
        quality: '128 kbps',
        estimatedSizeMb: 1100,
      ),
      Reciter(
        id: 'alafasy',
        name: 'Mishary Rashid Alafasy',
        nameArabic: 'مشاري راشد العفاسي',
        sourceName: 'EveryAyah',
        sourceAttributionUrl: 'https://everyayah.com',
        quality: '128 kbps',
        estimatedSizeMb: 1250,
      ),
    ];
  }

  @override
  Future<String> downloadSurahAudio({
    required String reciterId,
    required int surahNumber,
    void Function(double progress)? onProgress,
  }) async {
    onProgress?.call(0.5);
    if (simulateSlowDownload && slowDownloadCompleter != null) {
      await slowDownloadCompleter!.future;
    }
    onProgress?.call(1.0);
    downloadedKeys.add('$reciterId:$surahNumber');
    return '/fake/path/$reciterId/$surahNumber.mp3';
  }

  @override
  Future<void> deleteDownloadedAudio({
    required String reciterId,
    required int surahNumber,
  }) async {
    deletedKeys.add('$reciterId:$surahNumber');
    downloadedKeys.remove('$reciterId:$surahNumber');
  }

  @override
  Future<int> getDownloadedBytes({required String reciterId}) async {
    return mockStorage[reciterId] ?? 0;
  }

  @override
  Future<void> deleteReciterAudio({required String reciterId}) async {
    mockStorage.remove(reciterId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAudioProvider fakeProvider;
  late AudioDownloadQueueManager queueManager;

  setUp(() {
    fakeProvider = FakeAudioProvider();
    queueManager = AudioDownloadQueueManager(fakeProvider);
  });

  group('AudioDownloadQueueManager (WP-3.2)', () {
    test('enqueues and processes surah audio downloads sequentially', () async {
      queueManager.enqueue('husary', 1);
      queueManager.enqueue('husary', 2);

      // Wait a tick for async processing
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final task1 = queueManager.getTask('husary', 1);
      final task2 = queueManager.getTask('husary', 2);

      expect(task1?.status, equals(AudioQueueTaskStatus.completed));
      expect(task1?.progress, equals(1.0));
      expect(task2?.status, equals(AudioQueueTaskStatus.completed));
      expect(task2?.progress, equals(1.0));

      expect(fakeProvider.downloadedKeys, contains('husary:1'));
      expect(fakeProvider.downloadedKeys, contains('husary:2'));
    });

    test('pause and resume downloads', () async {
      fakeProvider.simulateSlowDownload = true;
      fakeProvider.slowDownloadCompleter = Completer<void>();

      queueManager.enqueue('alafasy', 114);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // Task is now downloading
      expect(queueManager.getTask('alafasy', 114)?.status, equals(AudioQueueTaskStatus.downloading));

      // Pause it
      queueManager.pause('alafasy', 114);
      expect(queueManager.getTask('alafasy', 114)?.status, equals(AudioQueueTaskStatus.paused));

      // Unblock and resume
      fakeProvider.slowDownloadCompleter!.complete();
      queueManager.resume('alafasy', 114);

      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(queueManager.getTask('alafasy', 114)?.status, equals(AudioQueueTaskStatus.completed));
    });

    test('cancel removes task and deletes audio file', () async {
      queueManager.enqueue('husary', 36);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      await queueManager.cancel('husary', 36);
      expect(queueManager.getTask('husary', 36)?.status, equals(AudioQueueTaskStatus.cancelled));
      expect(fakeProvider.deletedKeys, contains('husary:36'));
    });

    test('getStorageBreakdown reports accurate storage usage per reciter', () async {
      final breakdown = await queueManager.getStorageBreakdown();

      expect(breakdown.reciters.length, equals(2));
      final husaryInfo = breakdown.reciters.firstWhere((r) => r.reciterId == 'husary');
      expect(husaryInfo.megabytes, closeTo(25.0, 0.1));
      expect(husaryInfo.formattedSize, contains('MB'));

      final alafasyInfo = breakdown.reciters.firstWhere((r) => r.reciterId == 'alafasy');
      expect(alafasyInfo.megabytes, closeTo(10.0, 0.1));

      expect(breakdown.totalMegabytes, closeTo(35.0, 0.1));
      expect(breakdown.formattedTotalSize, contains('35.0 MB'));
    });

    test('enqueuing unlicensed reciter with DefaultAudioProvider fails with AudioLicensingException', () async {
      final liveDefaultProvider = DefaultAudioProvider();
      final liveQueueManager = AudioDownloadQueueManager(liveDefaultProvider);

      liveQueueManager.enqueue('unlicensed_reciter', 1);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final task = liveQueueManager.getTask('unlicensed_reciter', 1);
      expect(task, isNotNull);
      expect(task?.status, equals(AudioQueueTaskStatus.failed));
      expect(task?.errorMessage, contains('AudioLicensingException'));
      expect(task?.errorMessage, contains('not been cleared'));
    });
  });
}
