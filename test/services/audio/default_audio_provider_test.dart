import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/content_providers/audio_provider.dart';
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

  group('DefaultAudioProvider - Audio Licensing Gate', () {
    test('getAvailableReciters returns cleared reciters by default', () async {
      final reciters = await provider.getAvailableReciters();
      expect(reciters.length, greaterThanOrEqualTo(6));
      expect(reciters.any((r) => r.id == 'husary'), isTrue);
      expect(reciters.any((r) => r.id == 'minshawy'), isTrue);
      expect(reciters.any((r) => r.id == 'abdulbaset'), isTrue);
      expect(reciters.any((r) => r.id == 'alafasy'), isTrue);
      expect(reciters.any((r) => r.id == 'anas_adam_cc_by_sa'), isTrue);
      expect(reciters.any((r) => r.id == 'aaqib_azeez_cc0'), isTrue);
    });

    test('unverifiedRecitersPendingClearance is empty when all Sheikhs are cleared', () {
      const pending = DefaultAudioProvider.unverifiedRecitersPendingClearance;
      expect(pending.isEmpty, isTrue);
    });

    test('downloadSurahAudio throws AudioLicensingException for streaming-only reciters', () async {
      expect(
        () => provider.downloadSurahAudio(reciterId: 'husary', surahNumber: 1),
        throwsA(isA<AudioLicensingException>()),
      );
      expect(
        () => provider.downloadSurahAudio(reciterId: 'alafasy', surahNumber: 2),
        throwsA(isA<AudioLicensingException>()),
      );
      expect(
        () => provider.downloadSurahAudio(reciterId: 'abdulbaset', surahNumber: 114),
        throwsA(isA<AudioLicensingException>()),
      );
      expect(
        () => provider.downloadSurahAudio(reciterId: 'minshawy', surahNumber: 36),
        throwsA(isA<AudioLicensingException>()),
      );
    });

    test('downloadAyahAudio throws AudioLicensingException for streaming-only reciters', () async {
      expect(
        () => provider.downloadAyahAudio(reciterId: 'husary', surahNumber: 1, ayahNumber: 1),
        throwsA(isA<AudioLicensingException>()),
      );
    });

    test('getAudioUrl and getAyahAudioUrl throw AudioLicensingException for unregistered reciters', () async {
      expect(
        () => provider.getAudioUrl(reciterId: 'unregistered_reciter', surahNumber: 1),
        throwsA(isA<AudioLicensingException>()),
      );
      expect(
        () => provider.getAyahAudioUrl(reciterId: 'unregistered_reciter', surahNumber: 1, ayahNumber: 1),
        throwsA(isA<AudioLicensingException>()),
      );
    });

    test('cleared reciters can be registered and accessed through provider', () async {
      const clearedReciter = Reciter(
        id: 'licensed_reciter',
        name: 'Licensed Reciter',
        nameArabic: 'مقرئ مرخص',
        sourceName: 'Licensed Scholarly Archive',
        sourceAttributionUrl: 'https://example.com/licensed_reciter/',
        supportsAyahPlayback: true,
      );

      final licensedProvider = DefaultAudioProvider(
        getBaseDirectory: () async => tempDir,
        clearedReciters: const [clearedReciter],
        surahUrlBuilder: (id, s) => 'https://example.com/$id/$s.mp3',
        ayahUrlBuilder: (id, s, a) => 'https://example.com/$id/${s}_$a.mp3',
      );

      final reciters = await licensedProvider.getAvailableReciters();
      expect(reciters.length, equals(1));
      expect(reciters.first.id, equals('licensed_reciter'));

      final surahUrl = await licensedProvider.getAudioUrl(reciterId: 'licensed_reciter', surahNumber: 1);
      expect(surahUrl, equals('https://example.com/licensed_reciter/1.mp3'));

      final ayahUrl = await licensedProvider.getAyahAudioUrl(
        reciterId: 'licensed_reciter',
        surahNumber: 1,
        ayahNumber: 1,
      );
      expect(ayahUrl, equals('https://example.com/licensed_reciter/1_1.mp3'));
    });

    test('reciters without supportsAyahPlayback fail-closed on getAyahAudioUrl', () async {
      final aaqibProvider = DefaultAudioProvider(
        getBaseDirectory: () async => tempDir,
        clearedReciters: const [DefaultAudioProvider.aaqibAzeezReciter],
      );

      expect(
        () => aaqibProvider.getAyahAudioUrl(
          reciterId: 'aaqib_azeez_cc0',
          surahNumber: 1,
          ayahNumber: 1,
        ),
        throwsA(
          isA<AudioLicensingException>().having(
            (e) => e.message,
            'message',
            contains('does not support individual verse playback'),
          ),
        ),
      );
    });

    test('husary and alafasy provide genuine EveryAyah verse endpoints', () async {
      final everyAyahProvider = DefaultAudioProvider(
        getBaseDirectory: () async => tempDir,
        clearedReciters: const [
          DefaultAudioProvider.husaryReciter,
          DefaultAudioProvider.alafasyReciter,
        ],
      );

      final husaryAyahUrl = await everyAyahProvider.getAyahAudioUrl(
        reciterId: 'husary',
        surahNumber: 1,
        ayahNumber: 1,
      );
      expect(husaryAyahUrl, equals('https://everyayah.com/data/Husary_128kbps/001001.mp3'));

      final alafasyAyahUrl = await everyAyahProvider.getAyahAudioUrl(
        reciterId: 'alafasy',
        surahNumber: 114,
        ayahNumber: 6,
      );
      expect(alafasyAyahUrl, equals('https://everyayah.com/data/Alafasy_128kbps/114006.mp3'));
    });

    test('aaqibAzeezReciter provides verified Wikimedia Commons audio (81 CC0, 33 CC BY-SA 4.0) across all 114 surahs', () async {
      final aaqibProvider = DefaultAudioProvider(
        getBaseDirectory: () async => tempDir,
        clearedReciters: const [DefaultAudioProvider.aaqibAzeezReciter],
      );

      final reciters = await aaqibProvider.getAvailableReciters();
      expect(reciters.length, equals(1));
      final reciter = reciters.first;
      expect(reciter.id, equals('aaqib_azeez_cc0'));
      expect(reciter.isPartialCollection, isFalse);
      expect(reciter.availableSurahs, containsAll([1, 2, 18, 36, 55, 56, 62, 67, 73, 78, 87, 89, 91, 92, 94, 103, 108, 112, 113, 114]));
      expect(reciter.availableSurahs!.length, equals(114));

      // License Transparency: Full breakdown verification (81 CC0, 33 CC BY-SA 4.0)
      final cc0Surahs = reciter.availableSurahs!.where((s) => reciter.getSurahLicense(s).contains('CC0')).toList();
      final ccBySaSurahs = reciter.availableSurahs!.where((s) => reciter.getSurahLicense(s).contains('CC BY-SA')).toList();
      expect(cc0Surahs.length, equals(81), reason: 'Exactly 81 surahs are dedicated under CC0 1.0 Universal');
      expect(ccBySaSurahs.length, equals(33), reason: 'Exactly 33 surahs are licensed under CC BY-SA 4.0 International');

      // Verify specific landmark surahs and their exact license deeds
      expect(reciter.getSurahLicense(1), equals('CC0 1.0 Universal'));
      expect(reciter.getSurahLicense(18), equals('CC0 1.0 Universal'));
      expect(reciter.getSurahLicense(37), equals('CC BY-SA 4.0 International'));
      expect(reciter.getSurahLicense(46), equals('CC BY-SA 4.0 International'));
      expect(reciter.getSurahLicense(52), equals('CC BY-SA 4.0 International'));
      expect(reciter.getSurahLicense(78), equals('CC BY-SA 4.0 International'));
      expect(reciter.getSurahLicense(112), equals('CC BY-SA 4.0 International'));
      expect(reciter.getSurahLicense(114), equals('CC0 1.0 Universal'));
      expect(reciter.getSurahLicenseUrl(1), equals('https://creativecommons.org/publicdomain/zero/1.0/'));
      expect(reciter.getSurahLicenseUrl(78), equals('https://creativecommons.org/licenses/by-sa/4.0/'));

      // Getting audio URL for available surah (Surah 1: Al-Fatiha) succeeds
      final fatihaUrl = await aaqibProvider.getAudioUrl(reciterId: 'aaqib_azeez_cc0', surahNumber: 1);
      expect(fatihaUrl, contains('wikimedia.org'));
      expect(fatihaUrl, contains('Al-Fatiha'));

      // Getting audio URL for newly verified CC0 surahs (e.g. Surah 18, 36) succeeds
      final kahfUrl = await aaqibProvider.getAudioUrl(reciterId: 'aaqib_azeez_cc0', surahNumber: 18);
      expect(kahfUrl, contains('wikimedia.org'));
      expect(kahfUrl, contains('Al-Kahf'));

      // Getting audio URL for Surah 2 (Al-Baqarah) now succeeds under complete collection
      final baqarahUrl = await aaqibProvider.getAudioUrl(reciterId: 'aaqib_azeez_cc0', surahNumber: 2);
      expect(baqarahUrl, contains('wikimedia.org'));
      expect(baqarahUrl, contains('Al-Baqarah'));

      // Getting audio URL for out-of-range surah (e.g. Surah 115) throws AudioLicensingException
      expect(
        () => aaqibProvider.getAudioUrl(reciterId: 'aaqib_azeez_cc0', surahNumber: 115),
        throwsA(isA<AudioLicensingException>()),
      );
    });

    test('anasAdamReciter provides verified partial collection (27 Surahs under CC BY-SA 4.0)', () async {
      final anasProvider = DefaultAudioProvider(
        getBaseDirectory: () async => tempDir,
        clearedReciters: const [DefaultAudioProvider.anasAdamReciter],
      );

      final reciters = await anasProvider.getAvailableReciters();
      expect(reciters.length, equals(1));
      final reciter = reciters.first;
      expect(reciter.id, equals('anas_adam_cc_by_sa'));
      expect(reciter.isPartialCollection, isTrue);
      expect(reciter.availableSurahs!.length, equals(27));
      expect(reciter.availableSurahs, containsAll([1, 69, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114]));
      expect(reciter.defaultLicense, equals('CC BY-SA 4.0 International'));
      expect(reciter.defaultLicenseUrl, equals('https://creativecommons.org/licenses/by-sa/4.0/'));

      // Audio URL for available Surah 1 (Al-Fatiha) succeeds
      final fatihaUrl = await anasProvider.getAudioUrl(reciterId: 'anas_adam_cc_by_sa', surahNumber: 1);
      expect(fatihaUrl, contains('wikimedia.org'));
      expect(fatihaUrl, endsWith('.ogg'));

      // Audio URL for Surah 95 uses .oga endpoint
      final teenUrl = await anasProvider.getAudioUrl(reciterId: 'anas_adam_cc_by_sa', surahNumber: 95);
      expect(teenUrl, contains('wikimedia.org'));
      expect(teenUrl, endsWith('.oga'));

      // Audio URL for unavailable Surah (e.g. Surah 2 Al-Baqarah) throws AudioLicensingException
      expect(
        () => anasProvider.getAudioUrl(reciterId: 'anas_adam_cc_by_sa', surahNumber: 2),
        throwsA(isA<AudioLicensingException>()),
      );
      expect(
        () => anasProvider.getAudioUrl(reciterId: 'anas_adam_cc_by_sa', surahNumber: 18),
        throwsA(isA<AudioLicensingException>()),
      );
    });
  });

    test('Anasskoko verification: exact 27-surah coverage and rejection of unsupported surahs', () async {
      final reciters = await provider.getAvailableReciters();
      final reciter = reciters.firstWhere((r) => r.id == 'anas_adam_cc_by_sa');
      
      const expectedSurahs = [
        1, 69, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100,
        101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114,
      ];
      expect(reciter.availableSurahs, equals(expectedSurahs));

      // Unsupported surahs fail closed with AudioLicensingException and NEVER fallback
      for (final unsupported in [2, 3, 18, 36, 55, 67, 89]) {
        expect(
          () => provider.getAudioUrl(reciterId: reciter.id, surahNumber: unsupported),
          throwsA(isA<AudioLicensingException>()),
          reason: 'Surah $unsupported must fail-closed and never fallback to removed reciters',
        );
      }
    });

    test('Anasskoko verification: streaming URL resolution and canonical Commons metadata', () async {
      final reciters = await provider.getAvailableReciters();
      final reciter = reciters.firstWhere((r) => r.id == 'anas_adam_cc_by_sa');

      // Surah 1 Al-Fatiha
      final fatihaUrl = await provider.getAudioUrl(reciterId: reciter.id, surahNumber: 1);
      expect(fatihaUrl, startsWith('https://upload.wikimedia.org/wikipedia/commons/'));
      expect(fatihaUrl, endsWith('.ogg'));
      expect(reciter.getSurahSourceUrl(1), startsWith('https://commons.wikimedia.org/wiki/File:'));

      // Surah 95 At-Tin uses .oga
      final teenUrl = await provider.getAudioUrl(reciterId: reciter.id, surahNumber: 95);
      expect(teenUrl, endsWith('.oga'));
      expect(reciter.getSurahSourceUrl(95), contains('%D8%A7%D9%84%D8%AA%D9%8A%D9%86'));

      // Surah 114 An-Naas
      final naasUrl = await provider.getAudioUrl(reciterId: reciter.id, surahNumber: 114);
      expect(naasUrl, endsWith('.ogg'));
    });

    test('Anasskoko verification: ayah-by-ayah playback throws AudioLicensingException fail-closed', () async {
      final reciters = await provider.getAvailableReciters();
      final reciter = reciters.firstWhere((r) => r.id == 'anas_adam_cc_by_sa');

      expect(reciter.supportsAyahPlayback, isFalse);
      expect(
        () => provider.getAyahAudioUrl(reciterId: reciter.id, surahNumber: 1, ayahNumber: 1),
        throwsA(isA<AudioLicensingException>()),
      );
      expect(
        () => provider.downloadAyahAudio(reciterId: reciter.id, surahNumber: 1, ayahNumber: 1),
        throwsA(isA<AudioLicensingException>()),
      );
    });

    test('Anasskoko verification: download creates sidecar attribution file and deletion removes it', () async {
      // Simulate completed download file in storage
      final audioFile = File(p.join(tempDir.path, 'noor_audio', 'anas_adam_cc_by_sa', '001.ogg'));
      await audioFile.parent.create(recursive: true);
      await audioFile.writeAsString('Simulated OGG Vorbis payload');

      // Calling downloadSurahAudio on existing cached file promotes and writes attribution sidecar
      final downloadedPath = await provider.downloadSurahAudio(reciterId: 'anas_adam_cc_by_sa', surahNumber: 1);
      expect(p.canonicalize(downloadedPath), equals(p.canonicalize(audioFile.path)));

      final sidecar = File(p.join(tempDir.path, 'noor_audio', 'anas_adam_cc_by_sa', '001.attribution.json'));
      expect(sidecar.existsSync(), isTrue, reason: 'Attribution sidecar must exist next to downloaded recording');

      final sidecarContent = sidecar.readAsStringSync();
      expect(sidecarContent, contains('Anasskoko'));
      expect(sidecarContent, contains('CC BY-SA 4.0'));
      expect(sidecarContent, contains('commons.wikimedia.org'));

      // Deletion removes audio and sidecar
      await provider.deleteDownloadedAudio(reciterId: 'anas_adam_cc_by_sa', surahNumber: 1);
      expect(audioFile.existsSync(), isFalse);
      expect(sidecar.existsSync(), isFalse);
    });

  group('DefaultAudioProvider - Storage & Cleanup', () {
    test('isDownloaded reports correct state based on local file existence', () async {
      expect(await provider.isDownloaded(reciterId: 'husary', surahNumber: 1), isFalse);

      final surahFile = File('${tempDir.path}/noor_audio/husary/001.mp3');
      await surahFile.parent.create(recursive: true);
      await surahFile.writeAsString('Simulated MP3 payload');

      expect(await provider.isDownloaded(reciterId: 'husary', surahNumber: 1), isTrue);

      await provider.deleteDownloadedAudio(reciterId: 'husary', surahNumber: 1);
      expect(await provider.isDownloaded(reciterId: 'husary', surahNumber: 1), isFalse);
      expect(surahFile.existsSync(), isFalse);
    });

    test('isAyahDownloaded and deleteDownloadedAyah track per-verse files', () async {
      expect(
        await provider.isAyahDownloaded(reciterId: 'husary', surahNumber: 1, ayahNumber: 1),
        isFalse,
      );

      final ayahFile = File('${tempDir.path}/noor_audio/husary/001_001.mp3');
      await ayahFile.parent.create(recursive: true);
      await ayahFile.writeAsString('Ayah 1 MP3 data');

      expect(
        await provider.isAyahDownloaded(reciterId: 'husary', surahNumber: 1, ayahNumber: 1),
        isTrue,
      );

      await provider.deleteDownloadedAyah(reciterId: 'husary', surahNumber: 1, ayahNumber: 1);
      expect(
        await provider.isAyahDownloaded(reciterId: 'husary', surahNumber: 1, ayahNumber: 1),
        isFalse,
      );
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
  });
}
