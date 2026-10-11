import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/services/audio/default_audio_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late DefaultAudioProvider provider;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('noor_audio_test_');
    provider = DefaultAudioProvider(
      getBaseDirectory: () async => tempDir,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('getAvailableReciters returns verified reciters with legal sources', () async {
    final reciters = await provider.getAvailableReciters();
    expect(reciters.isNotEmpty, isTrue);
    expect(reciters.any((r) => r.id == 'husary'), isTrue);
    expect(reciters.any((r) => r.id == 'alafasy'), isTrue);
    expect(reciters.any((r) => r.id == 'abdulbaset'), isTrue);
    expect(reciters.any((r) => r.id == 'minshawy'), isTrue);

    for (final r in reciters) {
      expect(r.name.isNotEmpty, isTrue);
      expect(r.nameArabic.isNotEmpty, isTrue);
      expect(r.sourceName.isNotEmpty, isTrue);
      expect(r.sourceAttributionUrl.isNotEmpty, isTrue);
      expect(r.quality.isNotEmpty, isTrue);
    }
  });

  test('isDownloaded reports correct state based on local file existence', () async {
    expect(await provider.isDownloaded(reciterId: 'husary', surahNumber: 1), isFalse);

    // Create simulated downloaded file
    final surahFile = File('${tempDir.path}/noor_audio/husary/001.mp3');
    await surahFile.parent.create(recursive: true);
    await surahFile.writeAsString('Simulated MP3 payload');

    expect(await provider.isDownloaded(reciterId: 'husary', surahNumber: 1), isTrue);

    // Delete and re-check
    await provider.deleteDownloadedAudio(reciterId: 'husary', surahNumber: 1);
    expect(await provider.isDownloaded(reciterId: 'husary', surahNumber: 1), isFalse);
    expect(surahFile.existsSync(), isFalse);
  });

  test('isAyahDownloaded and deleteDownloadedAyah track per-verse files', () async {
    expect(
      await provider.isAyahDownloaded(reciterId: 'husary', surahNumber: 1, ayahNumber: 1),
      isFalse,
    );

    // Create simulated ayah file
    final ayahFile = File('${tempDir.path}/noor_audio/husary/001_001.mp3');
    await ayahFile.parent.create(recursive: true);
    await ayahFile.writeAsString('Ayah 1 MP3 data');

    expect(
      await provider.isAyahDownloaded(reciterId: 'husary', surahNumber: 1, ayahNumber: 1),
      isTrue,
    );

    // getAyahAudioUrl returns local path when downloaded
    final localUrl = await provider.getAyahAudioUrl(reciterId: 'husary', surahNumber: 1, ayahNumber: 1);
    expect(File(localUrl).existsSync(), isTrue);
    expect(localUrl.replaceAll('/', '\\'), equals(ayahFile.path.replaceAll('/', '\\')));

    // Delete ayah
    await provider.deleteDownloadedAyah(reciterId: 'husary', surahNumber: 1, ayahNumber: 1);
    expect(
      await provider.isAyahDownloaded(reciterId: 'husary', surahNumber: 1, ayahNumber: 1),
      isFalse,
    );
  });

  test('getAyahAudioUrl generates valid EveryAyah CDN URLs for all reciters', () async {
    final husaryAyahUrl = await provider.getAyahAudioUrl(
      reciterId: 'husary',
      surahNumber: 1,
      ayahNumber: 1,
    );
    expect(husaryAyahUrl, equals('https://everyayah.com/data/Husary_128kbps/001001.mp3'));

    final alafasyAyahUrl = await provider.getAyahAudioUrl(
      reciterId: 'alafasy',
      surahNumber: 2,
      ayahNumber: 255,
    );
    expect(alafasyAyahUrl, equals('https://everyayah.com/data/Alafasy_128kbps/002255.mp3'));

    final abdulbasetAyahUrl = await provider.getAyahAudioUrl(
      reciterId: 'abdulbaset',
      surahNumber: 114,
      ayahNumber: 6,
    );
    expect(abdulbasetAyahUrl, equals('https://everyayah.com/data/Abdul_Basit_Murattal_192kbps/114006.mp3'));

    final minshawyAyahUrl = await provider.getAyahAudioUrl(
      reciterId: 'minshawy',
      surahNumber: 36,
      ayahNumber: 1,
    );
    expect(minshawyAyahUrl, equals('https://everyayah.com/data/Minshawy_Murattal_128kbps/036001.mp3'));
  });

  test('getDownloadedBytes and deleteReciterAudio manage storage accurately', () async {
    expect(await provider.getDownloadedBytes(reciterId: 'alafasy'), equals(0));

    final file1 = File('${tempDir.path}/noor_audio/alafasy/001_001.mp3');
    await file1.parent.create(recursive: true);
    await file1.writeAsBytes(List.filled(1024, 0)); // 1 KB

    final file2 = File('${tempDir.path}/noor_audio/alafasy/001_002.mp3');
    await file2.writeAsBytes(List.filled(2048, 0)); // 2 KB

    final totalBytes = await provider.getDownloadedBytes(reciterId: 'alafasy');
    expect(totalBytes, equals(3072));

    await provider.deleteReciterAudio(reciterId: 'alafasy');
    expect(await provider.getDownloadedBytes(reciterId: 'alafasy'), equals(0));
    expect(file1.existsSync(), isFalse);
    expect(file2.existsSync(), isFalse);
  });
}
