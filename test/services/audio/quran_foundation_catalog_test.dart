import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/content_providers/audio_provider.dart';
import 'package:noor/services/audio/default_audio_provider.dart';
import 'package:noor/services/audio/quran_foundation_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late DefaultAudioProvider provider;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('noor_qf_test_');
    provider = DefaultAudioProvider(
      getBaseDirectory: () async => tempDir,
      clearedReciters: QuranFoundationCatalog.clearedReciters,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('Quran Foundation Content CDN Catalog Suite', () {
    test('clearedReciters is empty because all QF reciters have unresolved master recording rights', () {
      const reciters = QuranFoundationCatalog.clearedReciters;
      expect(reciters, isEmpty, reason: 'Unresolved reciters must not be present in clearedReciters');
    });

    test('disabledUnresolvedReciters contains all 12 candidate QF reciters marked not license-verified', () {
      const reciters = QuranFoundationCatalog.disabledUnresolvedReciters;
      expect(reciters.length, equals(12));

      final ids = reciters.map((r) => r.id).toSet();
      expect(
        ids,
        equals({
          'qf_sudais',
          'qf_shatri',
          'qf_rifai',
          'qf_shuraym',
          'qf_alafasy',
          'qf_abdulbaset_murattal',
          'qf_abdulbaset_mujawwad',
          'qf_minshawi_murattal',
          'qf_minshawi_mujawwad',
          'qf_husary',
          'qf_husary_muallim',
          'qf_tablawi',
        }),
      );

      for (final r in reciters) {
        expect(r.isLicenseVerified, isFalse, reason: '${r.name} has unresolved sound recording rights');
      }
    });

    test('catalog parsing: parseRecitationsCatalog normalizes official QF API payload', () {
      final sampleJson = {
        'recitations': [
          {
            'id': 3,
            'reciter_name': 'Abdur-Rahman as-Sudais',
            'style': null,
            'translated_name': {
              'name': 'Abdur-Rahman as-Sudais',
              'language_name': 'english',
            },
          },
          {
            'id': 1,
            'reciter_name': 'AbdulBaset AbdulSamad',
            'style': 'Mujawwad',
            'translated_name': {
              'name': 'AbdulBaset AbdulSamad',
              'language_name': 'english',
            },
          },
          {
            'id': 12,
            'reciter_name': 'Mahmoud Khalil Al-Husary',
            'style': 'Muallim',
            'translated_name': {
              'name': 'Mahmoud Khalil Al-Husary',
              'language_name': 'english',
            },
          },
        ],
      };

      final parsed = QuranFoundationCatalog.parseRecitationsCatalog(sampleJson);
      expect(parsed.length, equals(3));

      expect(parsed[0]['id'], equals(3));
      expect(parsed[0]['reciter_name'], equals('Abdur-Rahman as-Sudais'));
      expect(parsed[0]['style'], equals('Murattal')); // default fallback

      expect(parsed[1]['id'], equals(1));
      expect(parsed[1]['style'], equals('Mujawwad'));

      expect(parsed[2]['id'], equals(12));
      expect(parsed[2]['style'], equals('Muallim'));
    });

    test('formatAyahCdnUrl constructs properly padded direct CDN verse audio endpoints for verification', () {
      // Surah 1, Ayah 1
      expect(
        QuranFoundationCatalog.formatAyahCdnUrl('qf_sudais', 1, 1),
        equals('https://verses.quran.com/Sudais/mp3/001001.mp3'),
      );
      expect(
        QuranFoundationCatalog.formatAyahCdnUrl('qf_shatri', 1, 1),
        equals('https://verses.quran.com/Shatri/mp3/001001.mp3'),
      );
      expect(
        QuranFoundationCatalog.formatAyahCdnUrl('qf_rifai', 1, 7),
        equals('https://verses.quran.com/Rifai/mp3/001007.mp3'),
      );
      expect(
        QuranFoundationCatalog.formatAyahCdnUrl('qf_shuraym', 112, 1),
        equals('https://verses.quran.com/Shuraym/mp3/112001.mp3'),
      );
      expect(
        QuranFoundationCatalog.formatAyahCdnUrl('qf_alafasy', 114, 6),
        equals('https://verses.quran.com/Alafasy/mp3/114006.mp3'),
      );
      expect(
        QuranFoundationCatalog.formatAyahCdnUrl('qf_abdulbaset_murattal', 2, 255),
        equals('https://verses.quran.com/AbdulBaset/Murattal/mp3/002255.mp3'),
      );
      expect(
        QuranFoundationCatalog.formatAyahCdnUrl('qf_abdulbaset_mujawwad', 2, 255),
        equals('https://verses.quran.com/AbdulBaset/Mujawwad/mp3/002255.mp3'),
      );
      expect(
        QuranFoundationCatalog.formatAyahCdnUrl('qf_minshawi_murattal', 36, 1),
        equals('https://verses.quran.com/Minshawi/Murattal/mp3/036001.mp3'),
      );
      expect(
        QuranFoundationCatalog.formatAyahCdnUrl('qf_minshawi_mujawwad', 36, 1),
        equals('https://verses.quran.com/Minshawi/Mujawwad/mp3/036001.mp3'),
      );
    });

    test('getAyahUrl throws AudioLicensingException fail-closed for all QF reciters', () {
      expect(
        () => QuranFoundationCatalog.getAyahUrl('qf_sudais', 1, 1),
        throwsA(isA<AudioLicensingException>()),
      );
      expect(
        () => QuranFoundationCatalog.getAyahUrl('qf_alafasy', 1, 1),
        throwsA(isA<AudioLicensingException>()),
      );
      expect(
        () => QuranFoundationCatalog.getAyahUrl('qf_husary', 1, 1),
        throwsA(isA<AudioLicensingException>()),
      );
    });

    test('unverified mirror reciters are documented with explicit disabled status', () {
      const mirrorMap = QuranFoundationCatalog.disabledUnverifiedMirrorRecitersStatus;
      expect(mirrorMap.containsKey('qf_husary'), isTrue);
      expect(mirrorMap.containsKey('qf_husary_muallim'), isTrue);
      expect(mirrorMap.containsKey('qf_tablawi'), isTrue);
    });

    test('DefaultAudioProvider blocks all QF reciters with AudioLicensingException fail-closed', () async {
      expect(
        () => provider.getAyahAudioUrl(
          reciterId: 'qf_sudais',
          surahNumber: 1,
          ayahNumber: 1,
        ),
        throwsA(isA<AudioLicensingException>()),
      );

      expect(
        () => provider.getAyahAudioUrl(
          reciterId: 'qf_alafasy',
          surahNumber: 112,
          ayahNumber: 1,
        ),
        throwsA(isA<AudioLicensingException>()),
      );

      expect(
        () => provider.getAyahAudioUrl(
          reciterId: 'qf_husary',
          surahNumber: 1,
          ayahNumber: 1,
        ),
        throwsA(isA<AudioLicensingException>()),
      );
    });

    test('downloadAyahAudio throws AudioLicensingException for disabled QF reciters', () async {
      expect(
        () => provider.downloadAyahAudio(
          reciterId: 'qf_sudais',
          surahNumber: 1,
          ayahNumber: 1,
        ),
        throwsA(isA<AudioLicensingException>()),
      );
    });

    test('downloadSurahAudio throws AudioLicensingException for disabled QF reciters', () async {
      expect(
        () => provider.downloadSurahAudio(
          reciterId: 'qf_shatri',
          surahNumber: 1,
        ),
        throwsA(isA<AudioLicensingException>()),
      );
    });

    test('coverage gaps: candidate whole-surah reciters are documented with missing verse endpoints', () {
      const statusMap = QuranFoundationCatalog.candidateWholeSurahRecitersStatus;
      expect(statusMap.containsKey('ahmed_alajmy'), isTrue);
      expect(statusMap.containsKey('saad_alghamdi'), isTrue);
      expect(statusMap.containsKey('maher_almuaiqly'), isTrue);
      expect(statusMap.containsKey('khalifah_altunaiji'), isTrue);
      expect(statusMap.containsKey('abdullah_ali_jabir'), isTrue);
      expect(statusMap.containsKey('bandar_baleela'), isTrue);
      expect(statusMap.containsKey('yasser_ad_dussary'), isTrue);
    });

    test('attribution: all 12 disabled reciters include proper source attribution and legal terms link', () {
      for (final reciter in QuranFoundationCatalog.disabledUnresolvedReciters) {
        expect(reciter.sourceName, equals('Quran Foundation Content API (api.quran.com)'));
        expect(reciter.sourceAttributionUrl, equals('https://api-docs.quran.com/legal/developer-terms/'));
        expect(reciter.defaultLicenseUrl, equals('https://api-docs.quran.com/legal/developer-terms/'));
      }
    });

    test('legal policies: non-infringement disclaimer, indemnity, attribution distinction, zero secrets', () {
      expect(QuranFoundationCatalog.architectureNotice, contains('zero runtime client secrets'));
      expect(QuranFoundationCatalog.credentialPolicy, contains('Zero private credentials'));
      expect(QuranFoundationCatalog.asIsWarrantyDisclaimer, contains('Section 8.1'));
      expect(QuranFoundationCatalog.asIsWarrantyDisclaimer, contains('do not establish third-party recording clearance'));
      expect(QuranFoundationCatalog.revocabilityClause, contains('Section 5 & 6'));
      expect(QuranFoundationCatalog.developerIndemnityClause, contains('Section 9'));
      expect(QuranFoundationCatalog.attributionDistinctionClause, contains('Section 3.1 & 2.2'));
      expect(QuranFoundationCatalog.offlineDownloadPolicy, contains('Section 3.1'));
    });

    test('streaming-only storage behavior: local storage reports 0 bytes for QF streaming reciters', () async {
      final bytes = await provider.getDownloadedBytes(reciterId: 'qf_sudais');
      expect(bytes, equals(0));

      final isDownloaded = await provider.isAyahDownloaded(
        reciterId: 'qf_sudais',
        surahNumber: 1,
        ayahNumber: 1,
      );
      expect(isDownloaded, isFalse);
    });
  });
}
