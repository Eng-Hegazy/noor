import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/licensing/release_licensing_gate.dart';
import 'package:path/path.dart' as p;

void main() {
  group('NOOR Fail-Closed Release Licensing Gate Tests', () {
    late Directory tempDir;
    late File manifestFile;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('noor_licensing_gate_test_');
      manifestFile = File(p.join(tempDir.path, 'content-sources.json'));
    });

    tearDown(() {
      try {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      } catch (_) {}
    });

    test('Current project manifest passes release builds with cleared assets and Pickthall removed from build', () {
      final projectRoot = Directory.current.path;
      final realManifest = File(p.join(projectRoot, 'licenses', 'content-sources.json'));

      expect(realManifest.existsSync(), isTrue, reason: 'Real content-sources.json must exist');

      final result = ReleaseLicensingGate.validateFile(
        realManifest,
        rootDirectoryPath: projectRoot,
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isFalse, reason: 'Release build should be cleared when all shipped assets are cleared');
      expect(result.isCleared, isTrue);
      expect(result.blockedIssues, isEmpty);

      final report = result.generateDiagnosticReport();
      expect(report, contains('NOOR RELEASE LICENSING GATE: PASSED'));
      expect(report, contains('RELEASE / STORE'));
    });

    test('Current project manifest permits local developer debug builds with warning notices', () {
      final projectRoot = Directory.current.path;
      final realManifest = File(p.join(projectRoot, 'licenses', 'content-sources.json'));

      final result = ReleaseLicensingGate.validateFile(
        realManifest,
        rootDirectoryPath: projectRoot,
        isReleaseBuild: false,
      );

      expect(result.isBlocked, isFalse, reason: 'Debug builds must not be blocked');
      expect(result.isCleared, isTrue);
      expect(result.blockedIssues, isEmpty);

      final report = result.generateDiagnosticReport();
      expect(report, contains('NOOR RELEASE LICENSING GATE: PASSED'));
      expect(report, contains('DEVELOPMENT / DEBUG'));
    });

    test('Sample metadata with UNRESOLVED status fails closed in release build', () {
      final sampleManifest = {
        'releaseVerdict': 'RESEARCH_COMPLETED — LEGAL_REVIEW_REQUIRED',
        'geographicScope': 'Scope under review',
        'assets': [
          {
            'filePath': 'assets/sample.txt',
            'contentType': 'Sample Text',
            'clearanceStatus': 'LEGAL_REVIEW_REQUIRED',
            'commercialRedistribution': false,
            'offlineBundling': true,
          },
        ],
      };

      final result = ReleaseLicensingGate.validate(
        manifest: sampleManifest,
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isTrue);
      expect(result.blockedIssues.any((i) => i.filePath == 'assets/sample.txt'), isTrue);
      expect(
        result.blockedIssues.firstWhere((i) => i.filePath == 'assets/sample.txt').currentStatus,
        equals('LEGAL_REVIEW_REQUIRED'),
      );
    });

    test('Sample metadata with UNVERIFIED status fails closed in release build', () {
      final sampleManifest = {
        'releaseVerdict': 'READY_FOR_COMMERCIAL_RELEASE',
        'geographicScope': 'Global',
        'assets': [
          {
            'filePath': 'assets/unverified_asset.txt',
            'contentType': 'Unverified Text',
            'clearanceStatus': 'UNVERIFIED',
            'commercialRedistribution': false,
            'offlineBundling': true,
          },
        ],
      };

      final result = ReleaseLicensingGate.validate(
        manifest: sampleManifest,
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isTrue);
      expect(result.blockedIssues.any((i) => i.filePath == 'assets/unverified_asset.txt'), isTrue);
    });

    test('Sample metadata with NOT_AUTHORIZED status fails closed in release build', () {
      final sampleManifest = {
        'releaseVerdict': 'READY_FOR_COMMERCIAL_RELEASE',
        'geographicScope': 'Global',
        'assets': [
          {
            'filePath': 'assets/unauthorized_asset.txt',
            'contentType': 'Unauthorized Text',
            'clearanceStatus': 'NOT_AUTHORIZED_FOR_DISTRIBUTION',
            'commercialRedistribution': false,
            'offlineBundling': true,
          },
        ],
      };

      final result = ReleaseLicensingGate.validate(
        manifest: sampleManifest,
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isTrue);
      expect(result.blockedIssues.any((i) => i.filePath == 'assets/unauthorized_asset.txt'), isTrue);
    });

    test('Anti-Bypass Protection: Changing status to CLEARED without legalClearance fails closed', () {
      final sampleManifest = {
        'releaseVerdict': 'READY_FOR_COMMERCIAL_RELEASE',
        'geographicScope': 'Global',
        'assets': [
          {
            'filePath': 'assets/database/en.pickthall.txt',
            'author': 'Mohammed Marmaduke Pickthall (1875-1936)',
            'clearanceStatus': 'CLEARED',
            'commercialRedistribution': true,
            'offlineBundling': true,
          },
        ],
      };

      final result = ReleaseLicensingGate.validate(
        manifest: sampleManifest,
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isTrue);
      final issue = result.blockedIssues.firstWhere((i) => i.filePath.contains('pickthall'));
      expect(issue.failureReason, contains('missing mandatory \'legalClearance\' evidence block'));
    });

    test('Anti-Bypass Protection: Placeholder legalClearance values fail closed', () {
      final sampleManifest = {
        'releaseVerdict': 'READY_FOR_COMMERCIAL_RELEASE',
        'geographicScope': 'Global',
        'assets': [
          {
            'filePath': 'assets/database/en.pickthall.txt',
            'author': 'Mohammed Marmaduke Pickthall',
            'clearanceStatus': 'CLEARED',
            'commercialRedistribution': true,
            'offlineBundling': true,
            'legalClearance': {
              'legalOpinionReference': 'TODO',
              'counselSignOff': 'TBD',
              'counselReviewDate': 'invalid-date',
              'clearedTerritories': <String>[],
            },
          },
        ],
      };

      final result = ReleaseLicensingGate.validate(
        manifest: sampleManifest,
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isTrue);
      final issue = result.blockedIssues.firstWhere((i) => i.filePath.contains('pickthall'));
      expect(issue.failureReason, contains('Invalid or incomplete legal clearance evidence'));
      expect(issue.failureReason, contains('legalOpinionReference is missing or placeholder'));
      expect(issue.failureReason, contains('counselSignOff is missing or placeholder'));
      expect(issue.failureReason, contains('counselReviewDate is invalid'));
      expect(issue.failureReason, contains('clearedTerritories is empty'));
    });

    test('Anti-Bypass Protection: Missing evidence document file fails closed', () {
      final sampleManifest = {
        'releaseVerdict': 'READY_FOR_COMMERCIAL_RELEASE',
        'geographicScope': 'US, GB, CA',
        'assets': [
          {
            'filePath': 'assets/database/en.pickthall.txt',
            'author': 'Mohammed Marmaduke Pickthall',
            'clearanceStatus': 'CLEARED',
            'commercialRedistribution': true,
            'offlineBundling': true,
            'legalClearance': {
              'legalOpinionReference': 'LEGAL-MEMO-2026-001',
              'counselSignOff': 'Sterling & Partners LLP',
              'counselReviewDate': '2026-05-15',
              'clearedTerritories': ['US', 'GB'],
              'evidenceDocument': 'docs/legal/opinion_nonexistent.pdf',
              'evidenceHash': 'ABC1234567890',
            },
          },
        ],
      };

      final result = ReleaseLicensingGate.validate(
        manifest: sampleManifest,
        rootDirectoryPath: tempDir.path,
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isTrue);
      final issue = result.blockedIssues.firstWhere((i) => i.filePath.contains('pickthall'));
      expect(issue.failureReason, contains('evidenceDocument does not exist on disk'));
    });

    test('Anti-Bypass Protection: Evidence document with mismatched SHA-256 hash fails closed', () {
      final fakeDocDir = Directory(p.join(tempDir.path, 'docs', 'legal'))..createSync(recursive: true);
      File(p.join(fakeDocDir.path, 'opinion.pdf')).writeAsStringSync('Formal legal opinion content.');

      final sampleManifest = {
        'releaseVerdict': 'READY_FOR_COMMERCIAL_RELEASE',
        'geographicScope': 'US, GB',
        'assets': [
          {
            'filePath': 'assets/database/en.pickthall.txt',
            'author': 'Mohammed Marmaduke Pickthall',
            'clearanceStatus': 'CLEARED',
            'commercialRedistribution': true,
            'offlineBundling': true,
            'legalClearance': {
              'legalOpinionReference': 'LEGAL-MEMO-2026-001',
              'counselSignOff': 'Sterling & Partners LLP',
              'counselReviewDate': '2026-05-15',
              'clearedTerritories': ['US', 'GB'],
              'evidenceDocument': 'docs/legal/opinion.pdf',
              'evidenceHash': '0000000000000000000000000000000000000000000000000000000000000000',
            },
          },
        ],
      };

      final result = ReleaseLicensingGate.validate(
        manifest: sampleManifest,
        rootDirectoryPath: tempDir.path,
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isTrue);
      final issue = result.blockedIssues.firstWhere((i) => i.filePath.contains('pickthall'));
      expect(issue.failureReason, contains('evidenceHash mismatch'));
    });

    test('Properly cleared sample content metadata passes release validation', () {
      final assetDir = Directory(p.join(tempDir.path, 'assets', 'database'))..createSync(recursive: true);
      final assetFile = File(p.join(assetDir.path, 'en.pickthall.txt'))..writeAsStringSync('1|1|In the name of Allah');
      final assetHash = sha256.convert(assetFile.readAsBytesSync()).toString().toUpperCase();

      final legalDir = Directory(p.join(tempDir.path, 'docs', 'legal'))..createSync(recursive: true);
      final legalFile = File(p.join(legalDir.path, 'pickthall_opinion.pdf'))
        ..writeAsStringSync('Complete formal legal opinion memo by copyright counsel.');
      final legalHash = sha256.convert(legalFile.readAsBytesSync()).toString().toUpperCase();

      final sampleManifest = {
        'releaseVerdict': 'READY_FOR_COMMERCIAL_RELEASE',
        'geographicScope': 'United States, United Kingdom (Cleared by Counsel)',
        'assets': [
          {
            'filePath': 'assets/database/en.pickthall.txt',
            'author': 'Mohammed Marmaduke Pickthall (1875-1936)',
            'clearanceStatus': 'CLEARED_WITH_DOCUMENTED_SCOPE',
            'commercialRedistribution': true,
            'offlineBundling': true,
            'sha256': assetHash,
            'legalClearance': {
              'legalOpinionReference': 'LEGAL-MEMO-2026-001',
              'counselSignOff': 'Sterling & Partners LLP',
              'counselReviewDate': '2026-05-15',
              'clearedTerritories': ['US', 'GB'],
              'evidenceDocument': 'docs/legal/pickthall_opinion.pdf',
              'evidenceHash': legalHash,
            },
          },
        ],
      };

      final result = ReleaseLicensingGate.validate(
        manifest: sampleManifest,
        rootDirectoryPath: tempDir.path,
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isFalse);
      expect(result.isCleared, isTrue);
      expect(result.blockedIssues, isEmpty);
      expect(result.generateDiagnosticReport(), contains('NOOR RELEASE LICENSING GATE: PASSED'));
    });

    test('Missing manifest file fails closed', () {
      final nonExistent = File(p.join(tempDir.path, 'missing_file.json'));
      final result = ReleaseLicensingGate.validateFile(nonExistent, isReleaseBuild: true);

      expect(result.isBlocked, isTrue);
      expect(result.topLevelVerdict, equals('FILE_NOT_FOUND'));
    });

    test('Corrupted JSON manifest fails closed', () {
      manifestFile.writeAsStringSync('{ invalid json content: [ ]');
      final result = ReleaseLicensingGate.validateFile(manifestFile, isReleaseBuild: true);

      expect(result.isBlocked, isTrue);
      expect(result.topLevelVerdict, equals('INVALID_JSON'));
    });

    test('Asset marked REMOVED_FROM_BUILD fails closed if physical file exists on disk', () {
      final purgedDir = Directory(p.join(tempDir.path, 'assets', 'database'))..createSync(recursive: true);
      File(p.join(purgedDir.path, 'en.sahih.txt')).writeAsStringSync('Saheeh translation text');

      final sampleManifest = {
        'releaseVerdict': 'READY_FOR_COMMERCIAL_RELEASE',
        'geographicScope': 'Global',
        'assets': [
          {
            'filePath': 'assets/database/en.sahih.txt',
            'clearanceStatus': 'REMOVED_FROM_BUILD',
            'action': 'REPLACED BY PICKTHALL',
          },
        ],
      };

      final result = ReleaseLicensingGate.validate(
        manifest: sampleManifest,
        rootDirectoryPath: tempDir.path,
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isTrue);
      final issue = result.blockedIssues.firstWhere((i) => i.filePath.contains('sahih'));
      expect(issue.failureReason, contains('designated as REMOVED_FROM_BUILD, but the physical file exists on disk'));
    });

    test('Anti-Bypass Protection: Catalog expectation cannot substitute for missing or UNKNOWN upstream license in reciter manifest', () {
      final licDir = Directory(p.join(tempDir.path, 'licenses'))..createSync(recursive: true);
      final manifestJson = {
        'manifestVersion': '1.0.0',
        'generatedDate': '2026-10-18',
        'reciters': [
          {
            'reciterId': 'aaqib_azeez_cc0',
            'name': 'Qari Aaqib Azeez',
            'recordings': [
              {
                'surahNumber': 1,
                'canonicalFilePageUrl': 'https://commons.wikimedia.org/wiki/File:Chapter_1.mp3',
                'canonicalMediaUrl': 'https://upload.wikimedia.org/wikipedia/commons/1/1a/Chapter_1.mp3',
                'filename': 'Chapter_1.mp3',
                'uploader': 'Atcovi',
                'verifiedLicense': 'UNKNOWN',
                'httpStatus': 200,
              },
            ],
          },
        ],
      };
      File(p.join(licDir.path, 'quran-recitations-verified-manifest.json'))
          .writeAsStringSync(jsonEncode(manifestJson));

      final sampleManifest = {
        'releaseVerdict': 'READY_FOR_COMMERCIAL_RELEASE',
        'geographicScope': 'Global',
        'assets': [
          {
            'filePath': 'services/audio/Wikimedia Commons (Aaqib Azeez Verified Collection)',
            'contentType': 'Quran Audio Recitations (Complete 114-Surah Collection)',
            'clearanceStatus': 'CLEARED',
            'commercialRedistribution': true,
            'offlineBundling': false,
          },
        ],
      };

      final result = ReleaseLicensingGate.validate(
        manifest: sampleManifest,
        rootDirectoryPath: tempDir.path,
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isTrue);
      final issue = result.blockedIssues.firstWhere(
        (i) => i.filePath.contains('quran-recitations-verified-manifest.json'),
      );
      expect(issue.currentStatus, equals('UNKNOWN_LICENSES_DETECTED'));
      expect(issue.failureReason, contains('missing or unknown upstream licenses'));
      expect(issue.failureReason, contains('catalog expectation cannot substitute for missing upstream metadata'));
    });

    test('Anti-Bypass Protection: Unsupported or non-commercial upstream license fails closed', () {
      final licDir = Directory(p.join(tempDir.path, 'licenses'))..createSync(recursive: true);
      final manifestJson = {
        'manifestVersion': '1.0.0',
        'generatedDate': '2026-10-18',
        'reciters': [
          {
            'reciterId': 'aaqib_azeez_cc0',
            'name': 'Qari Aaqib Azeez',
            'recordings': [
              {
                'surahNumber': 1,
                'canonicalFilePageUrl': 'https://commons.wikimedia.org/wiki/File:Chapter_1.mp3',
                'canonicalMediaUrl': 'https://upload.wikimedia.org/wikipedia/commons/1/1a/Chapter_1.mp3',
                'filename': 'Chapter_1.mp3',
                'uploader': 'Atcovi',
                'verifiedLicense': 'CC BY-NC 4.0', // Non-commercial violates release terms
                'httpStatus': 200,
              },
            ],
          },
        ],
      };
      File(p.join(licDir.path, 'quran-recitations-verified-manifest.json'))
          .writeAsStringSync(jsonEncode(manifestJson));

      final sampleManifest = {
        'releaseVerdict': 'READY_FOR_COMMERCIAL_RELEASE',
        'geographicScope': 'Global',
        'assets': [
          {
            'filePath': 'services/audio/Wikimedia Commons (Aaqib Azeez Verified Collection)',
            'contentType': 'Quran Audio Recitations',
            'clearanceStatus': 'CLEARED',
            'commercialRedistribution': true,
            'offlineBundling': false,
          },
        ],
      };

      final result = ReleaseLicensingGate.validate(
        manifest: sampleManifest,
        rootDirectoryPath: tempDir.path,
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isTrue);
      final issue = result.blockedIssues.firstWhere(
        (i) => i.filePath.contains('quran-recitations-verified-manifest.json'),
      );
      expect(issue.failureReason, contains('unsupported or mismatched licenses'));
    });

    test('Reciter manifest with unencoded or raw Arabic characters in canonical URL fails closed', () {
      final licDir = Directory(p.join(tempDir.path, 'licenses'))..createSync(recursive: true);
      final manifestJson = {
        'manifestVersion': '1.0.0',
        'generatedDate': '2026-10-18',
        'reciters': [
          {
            'reciterId': 'anas_adam_cc_by_sa',
            'name': 'Qari Anas Adam',
            'recordings': [
              {
                'surahNumber': 1,
                'canonicalFilePageUrl': 'https://commons.wikimedia.org/wiki/File:سورة_الفاتحة.ogg', // Unencoded Arabic
                'canonicalMediaUrl': 'https://upload.wikimedia.org/wikipedia/commons/1/1a/fatiha.ogg',
                'filename': 'fatiha.ogg',
                'uploader': 'Anasskoko',
                'verifiedLicense': 'CC BY-SA 4.0',
                'httpStatus': 200,
              },
            ],
          },
        ],
      };
      File(p.join(licDir.path, 'quran-recitations-verified-manifest.json'))
          .writeAsStringSync(jsonEncode(manifestJson));

      final sampleManifest = {
        'releaseVerdict': 'READY_FOR_COMMERCIAL_RELEASE',
        'geographicScope': 'Global',
        'assets': [
          {
            'filePath': 'services/audio/Wikimedia Commons (Anas Adam Verified Collection)',
            'contentType': 'Quran Audio Recitations',
            'clearanceStatus': 'CLEARED',
            'commercialRedistribution': true,
            'offlineBundling': false,
          },
        ],
      };

      final result = ReleaseLicensingGate.validate(
        manifest: sampleManifest,
        rootDirectoryPath: tempDir.path,
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isTrue);
      final issue = result.blockedIssues.firstWhere(
        (i) => i.filePath.contains('quran-recitations-verified-manifest.json'),
      );
      expect(issue.failureReason, contains('invalid canonical or media URLs'));
    });

    test('Missing quran-recitations-verified-manifest.json fails closed for cleared audio assets', () {
      final sampleManifest = {
        'releaseVerdict': 'READY_FOR_COMMERCIAL_RELEASE',
        'geographicScope': 'Global',
        'assets': [
          {
            'filePath': 'services/audio/Wikimedia Commons (Aaqib Azeez Verified Collection)',
            'contentType': 'Quran Audio Recitations',
            'clearanceStatus': 'CLEARED',
            'commercialRedistribution': true,
            'offlineBundling': false,
          },
        ],
      };

      final result = ReleaseLicensingGate.validate(
        manifest: sampleManifest,
        rootDirectoryPath: tempDir.path, // tempDir does not contain quran-recitations-verified-manifest.json
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isTrue);
      final issue = result.blockedIssues.firstWhere(
        (i) => i.filePath.contains('quran-recitations-verified-manifest.json'),
      );
      expect(issue.currentStatus, equals('MISSING'));
    });

    test('Anti-Bypass Protection: Unresolved audio configured as selectable in audio_providers.dart fails closed', () {
      final fakeLibDir = Directory(p.join(tempDir.path, 'lib', 'services', 'audio'))..createSync(recursive: true);
      File(p.join(fakeLibDir.path, 'audio_providers.dart')).writeAsStringSync('''
        final audioProvider = Provider<AudioProvider>((ref) {
          return DefaultAudioProvider(
            clearedReciters: const [
              DefaultAudioProvider.aaqibAzeezReciter,
              QuranFoundationCatalog.clearedReciters,
            ],
          );
        });
      ''');

      final sampleManifest = {
        'releaseVerdict': 'READY_FOR_COMMERCIAL_RELEASE',
        'geographicScope': 'Global',
        'assets': [
          {
            'filePath': 'services/audio/Quran Foundation CDN (verses.quran.com)',
            'contentType': 'Quran Verse-by-Verse Audio Streaming',
            'clearanceStatus': 'GATED_UNVERIFIED',
            'action': 'GATED STREAMING',
            'commercialRedistribution': false,
            'offlineBundling': false,
          },
        ],
      };

      final result = ReleaseLicensingGate.validate(
        manifest: sampleManifest,
        rootDirectoryPath: tempDir.path,
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isTrue);
      final issue = result.blockedIssues.firstWhere(
        (i) => i.filePath.contains('Quran Foundation'),
      );
      expect(issue.failureReason, contains('configured as selectable'));
    });

    test('Anti-Bypass Protection: Gated audio source with bundled physical audio files fails closed', () {
      final fakeAudioDir = Directory(p.join(tempDir.path, 'assets', 'audio'))..createSync(recursive: true);
      File(p.join(fakeAudioDir.path, '001001.mp3')).writeAsStringSync('dummy audio bytes');

      final sampleManifest = {
        'releaseVerdict': 'READY_FOR_COMMERCIAL_RELEASE',
        'geographicScope': 'Global',
        'assets': [
          {
            'filePath': 'services/audio/Quran Foundation CDN (verses.quran.com)',
            'contentType': 'Quran Verse-by-Verse Audio Streaming',
            'clearanceStatus': 'GATED_UNVERIFIED',
            'action': 'GATED STREAMING',
            'commercialRedistribution': false,
            'offlineBundling': false,
          },
        ],
      };

      final result = ReleaseLicensingGate.validate(
        manifest: sampleManifest,
        rootDirectoryPath: tempDir.path,
        isReleaseBuild: true,
      );

      expect(result.isBlocked, isTrue);
      final issue = result.blockedIssues.firstWhere(
        (i) => i.filePath.contains('Quran Foundation'),
      );
      expect(issue.failureReason, contains('Found bundled audio files in assets/audio/'));
    });
  });
}
