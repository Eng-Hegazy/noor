import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/content_providers/audio_provider.dart';
import 'package:noor/services/audio/default_audio_provider.dart';
import 'package:noor/services/audio/kfgqpc_audio_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late DefaultAudioProvider provider;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('noor_kfgqpc_test_');
    provider = DefaultAudioProvider(
      getBaseDirectory: () async => tempDir,
      clearedReciters: KfgqpcAudioCatalog.clearedReciters,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('KFGQPC Audio Catalog & Licensing Compliance Suite', () {
    test('clearedReciters is strictly empty (fail-closed) to prevent exposing unverified endpoints', () {
      const cleared = KfgqpcAudioCatalog.clearedReciters;
      expect(cleared, isEmpty, reason: 'Technical endpoints are unverified, so reciters must not be active');
    });

    test('officialPortalCandidates documents exactly 9 editions across 7 unique reciters', () {
      const portalCandidates = KfgqpcAudioCatalog.officialPortalCandidates;
      expect(portalCandidates.length, equals(9));
      expect(KfgqpcAudioCatalog.portalEditionCount, equals(9));
      expect(KfgqpcAudioCatalog.portalUniqueReciterCount, equals(7));

      final ids = portalCandidates.map((r) => r.id).toList();
      expect(ids, containsAll([
        'kfgqpc_hudhaify_hafs',
        'kfgqpc_hudhaify_shuba',
        'kfgqpc_hudhaify_qaloon',
        'kfgqpc_muaiqly',
        'kfgqpc_ayyub',
        'kfgqpc_muhanna',
        'kfgqpc_akhdar',
        'kfgqpc_siddiqi_susi',
        'kfgqpc_juhani_duri',
      ],),);

      // Verify the 5 Hafs editions
      final hafsEditions = portalCandidates.where((r) => r.quality.contains('Hafs')).toList();
      expect(hafsEditions.length, equals(5));
      final hafsIds = hafsEditions.map((r) => r.id).toList();
      expect(hafsIds, containsAll([
        'kfgqpc_hudhaify_hafs',
        'kfgqpc_muaiqly',
        'kfgqpc_ayyub',
        'kfgqpc_muhanna',
        'kfgqpc_akhdar',
      ],),);

      // Verify Hudhaify in Shu'bah
      final hudhaifyShuba = portalCandidates.firstWhere((r) => r.id == 'kfgqpc_hudhaify_shuba');
      expect(hudhaifyShuba.name, contains('Shu\'bah'));
      expect(hudhaifyShuba.nameArabic, contains('شعبة عن عاصم'));

      // Verify Hudhaify in Qalun
      final hudhaifyQalun = portalCandidates.firstWhere((r) => r.id == 'kfgqpc_hudhaify_qaloon');
      expect(hudhaifyQalun.name, contains('Qalun'));
      expect(hudhaifyQalun.nameArabic, contains('قالون عن نافع'));

      // Verify Uthman Al-Siddiqi in Susi
      final siddiqi = portalCandidates.firstWhere((r) => r.id == 'kfgqpc_siddiqi_susi');
      expect(siddiqi.name, contains('Al-Susi'));
      expect(siddiqi.nameArabic, contains('السوسي عن أبي عمرو'));

      // Verify Abdullah bin Awad Al-Juhani in Duri
      final juhani = portalCandidates.firstWhere((r) => r.id == 'kfgqpc_juhani_duri');
      expect(juhani.name, contains('Ad-Duri'));
      expect(juhani.nameArabic, contains('الدوري عن أبي عمرو'));

      // Verify Khalid Al-Muhanna is present on portal (not moved to archive)
      final muhanna = portalCandidates.firstWhere((r) => r.id == 'kfgqpc_muhanna');
      expect(muhanna.name, contains('Khalid ibn Sulaiman Al-Muhanna'));
      expect(muhanna.nameArabic, contains('خالد بن سليمان المهنا'));
    });

    test('archivalRecordingsNotOnPortal documents 3 archival recordings kept strictly separate from portal list', () {
      const archiveCandidates = KfgqpcAudioCatalog.archivalRecordingsNotOnPortal;
      expect(archiveCandidates.length, equals(3));

      final ids = archiveCandidates.map((r) => r.id).toList();
      expect(ids, containsAll([
        'kfgqpc_basfar',
        'kfgqpc_hafiz',
        'kfgqpc_dawsari_warsh',
      ],),);

      // Zero overlap between official portal candidates and separate archival recordings
      final portalIds = KfgqpcAudioCatalog.officialPortalCandidates.map((r) => r.id).toSet();
      for (final id in ids) {
        expect(portalIds.contains(id), isFalse, reason: 'Archival recording $id must not appear in official portal list');
      }
    });

    test('candidateInventory documents all 12 candidates and confirms 114-surah coverage is NOT inferred', () {
      const inventory = KfgqpcAudioCatalog.candidateInventory;
      expect(inventory.length, equals(12));

      for (final r in inventory) {
        expect(
          r.availableSurahs,
          isNull,
          reason: 'Coverage must remain unverified without wire enumeration',
        );
        expect(r.isPartialCollection, isTrue);
        expect(r.isLicenseVerified, isFalse);
        expect(r.supportsFullSurahPlayback, isTrue);
        expect(r.supportsAyahPlayback, isFalse);
        expect(r.sourceName, contains('King Fahd Glorious Quran Printing Complex'));
        expect(r.sourceAttributionUrl, equals('https://qc-dev.qurancomplex.gov.sa/quran-audios/'));
      }
    });

    test('archives exact official public permission text and unresolved status label', () {
      expect(
        KfgqpcAudioCatalog.officialPermissionTextArabic,
        equals('التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة'),
      );
      expect(
        KfgqpcAudioCatalog.officialPermissionTextEnglish,
        contains('available free for public use in computer applications, websites, and broadcast channels, inside and outside the Kingdom'),
      );
      expect(
        KfgqpcAudioCatalog.technicalStatusLabel,
        equals('permission identified; unresolved portal candidate inventory; technical endpoints unverified'),
      );
    });

    test('getSurahUrl throws AudioLicensingException fail-closed while endpoints remain unverified', () {
      expect(
        () => KfgqpcAudioCatalog.getSurahUrl('kfgqpc_muaiqly', 1),
        throwsA(isA<AudioLicensingException>()),
      );
      expect(
        () => KfgqpcAudioCatalog.getSurahUrl('kfgqpc_hudhaify_shuba', 1),
        throwsA(isA<AudioLicensingException>()),
      );
      expect(
        () => KfgqpcAudioCatalog.getSurahUrl('kfgqpc_siddiqi_susi', 1),
        throwsA(isA<AudioLicensingException>()),
      );
      expect(
        () => KfgqpcAudioCatalog.getSurahUrl('kfgqpc_juhani_duri', 1),
        throwsA(isA<AudioLicensingException>()),
      );
    });

    test('DefaultAudioProvider with empty clearedReciters exposes 0 playable reciters in UI', () async {
      final available = await provider.getAvailableReciters();
      expect(available, isEmpty);
    });

    test('DefaultAudioProvider blocks downloads for KFGQPC reciters fail-closed', () async {
      expect(
        () => provider.downloadSurahAudio(
          reciterId: 'kfgqpc_muhanna',
          surahNumber: 1,
        ),
        throwsA(isA<AudioLicensingException>()),
      );
      expect(
        () => provider.downloadAyahAudio(
          reciterId: 'kfgqpc_hudhaify_qaloon',
          surahNumber: 1,
          ayahNumber: 1,
        ),
        throwsA(isA<AudioLicensingException>()),
      );
    });

    test('DefaultAudioProvider blocks ayah-level playback for KFGQPC reciters fail-closed', () async {
      expect(
        () => provider.getAyahAudioUrl(
          reciterId: 'kfgqpc_hudhaify_shuba',
          surahNumber: 1,
          ayahNumber: 1,
        ),
        throwsA(isA<AudioLicensingException>()),
      );
    });
  });
}
