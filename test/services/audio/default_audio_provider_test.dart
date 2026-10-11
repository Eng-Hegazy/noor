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

    for (final r in reciters) {
      expect(r.name.isNotEmpty, isTrue);
      expect(r.sourceName.isNotEmpty, isTrue);
      expect(r.sourceAttributionUrl.isNotEmpty, isTrue);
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

  test('getAudioUrl generates valid streaming URLs for all reciters', () async {
    final husaryUrl = await provider.getAudioUrl(reciterId: 'husary', surahNumber: 1);
    expect(husaryUrl, contains('https://server13.mp3quran.net/husr/001.mp3'));

    final alafasyUrl = await provider.getAudioUrl(reciterId: 'alafasy', surahNumber: 114);
    expect(alafasyUrl, contains('https://server8.mp3quran.net/afs/114.mp3'));

    final abdulbasetUrl = await provider.getAudioUrl(reciterId: 'abdulbaset', surahNumber: 2);
    expect(abdulbasetUrl, contains('https://server7.mp3quran.net/basit/002.mp3'));
  });
}
