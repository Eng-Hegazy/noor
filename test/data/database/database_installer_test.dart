import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/database/database_installer.dart';
import 'package:noor/data/database/drift/noor_database.dart';

/// In-memory asset bundle for simulating asset loading scenarios.
class _MemoryAssetBundle extends AssetBundle {
  _MemoryAssetBundle(this._assets);

  final Map<String, ByteData> _assets;

  @override
  Future<ByteData> load(String key) async {
    final data = _assets[key];
    if (data == null) {
      throw Exception('Asset not found: $key');
    }
    return data;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late File realAssetDbFile;
  late List<int> realDbBytes;

  setUpAll(() {
    realAssetDbFile = File('assets/database/noor.sqlite');
    expect(
      realAssetDbFile.existsSync(),
      isTrue,
      reason: 'Bundled asset file must exist at assets/database/noor.sqlite',
    );
    realDbBytes = realAssetDbFile.readAsBytesSync();
  });

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('noor_installer_test_');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {
        // Ignored if temporary file locks on Windows delay directory deletion
      }
    }
  });

  AssetBundle createValidBundle() {
    final uint8List = Uint8List.fromList(realDbBytes);
    return _MemoryAssetBundle({
      DatabaseInstaller.defaultAssetPath: ByteData.view(uint8List.buffer),
    });
  }

  group('DatabaseInstaller Scenarios', () {
    test('Scenario A: Fresh install copies bundled database and verifies header & checksum',
        () async {
      final targetFile = File('${tempDir.path}/noor.sqlite');
      expect(targetFile.existsSync(), isFalse);

      const installer = DatabaseInstaller();
      final status = await installer.ensureInstalled(
        targetFile: targetFile,
        assetBundle: createValidBundle(),
      );

      expect(status, DatabaseInstallationStatus.installedFresh);
      expect(targetFile.existsSync(), isTrue);
      expect(targetFile.lengthSync(), DatabaseInstaller.canonicalDatabaseSizeBytes);

      // Verify staging temporary file was cleaned up
      final tempFile = File('${targetFile.path}.tmp');
      expect(tempFile.existsSync(), isFalse);
    });

    test('Scenario B: Second launch leaves existing database completely untouched',
        () async {
      final targetFile = File('${tempDir.path}/noor.sqlite');

      const installer = DatabaseInstaller();
      // First launch
      final status1 = await installer.ensureInstalled(
        targetFile: targetFile,
        assetBundle: createValidBundle(),
      );
      expect(status1, DatabaseInstallationStatus.installedFresh);

      final modifiedBefore = targetFile.lastModifiedSync();

      // Second launch
      final status2 = await installer.ensureInstalled(
        targetFile: targetFile,
        assetBundle: createValidBundle(),
      );
      expect(status2, DatabaseInstallationStatus.alreadyInstalled);
      expect(targetFile.existsSync(), isTrue);
      expect(targetFile.lastModifiedSync(), modifiedBefore);
    });

    test('Scenario C: Existing user data (bookmarks, settings) is preserved and never overwritten',
        () async {
      final targetFile = File('${tempDir.path}/noor.sqlite');

      const installer = DatabaseInstaller();
      await installer.ensureInstalled(
        targetFile: targetFile,
        assetBundle: createValidBundle(),
      );

      // User creates a bookmark and alters app settings
      final db = NoorDatabase.forTesting(NativeDatabase(targetFile));
      try {
        await db.customStatement(
          'INSERT INTO bookmarks (content_id, created_at) '
          "VALUES ('quran:1:1', '2026-10-01T12:00:00.000Z');",
        );
        await db.customStatement(
          'INSERT INTO app_settings (id, language_code, theme_mode) '
          "VALUES (1, 'ar', 'dark');",
        );
      } finally {
        await db.close();
      }

      // Next app launch triggers ensureInstalled
      final status = await installer.ensureInstalled(
        targetFile: targetFile,
        assetBundle: createValidBundle(),
      );
      expect(status, DatabaseInstallationStatus.alreadyInstalled);

      // Verify user data survived intact
      final dbAfter = NoorDatabase.forTesting(NativeDatabase(targetFile));
      try {
        final bookmarks = await dbAfter.customSelect('SELECT * FROM bookmarks;').get();
        expect(bookmarks.length, 1);
        expect(bookmarks.first.data['content_id'], 'quran:1:1');

        final settings = await dbAfter.customSelect(
          'SELECT * FROM app_settings WHERE id = 1;',
        ).getSingle();
        expect(settings.data['theme_mode'], 'dark');
        expect(settings.data['language_code'], 'ar');
      } finally {
        await dbAfter.close();
      }
    });

    test('Scenario D1: Corrupted asset with invalid SQLite header fails closed',
        () async {
      final targetFile = File('${tempDir.path}/corrupt_header.sqlite');
      final badBytes = Uint8List.fromList(List.filled(1024, 0x41)); // 'AAAA...'

      final corruptBundle = _MemoryAssetBundle({
        DatabaseInstaller.defaultAssetPath: ByteData.view(badBytes.buffer),
      });

      const installer = DatabaseInstaller();
      expect(
        () => installer.ensureInstalled(
          targetFile: targetFile,
          assetBundle: corruptBundle,
        ),
        throwsA(isA<DatabaseInstallationException>()),
      );

      // Verify target file was never created
      expect(targetFile.existsSync(), isFalse);

      // Verify temporary staging file was cleaned up
      expect(File('${targetFile.path}.tmp').existsSync(), isFalse);
    });

    test('Scenario D2: Corrupted asset with checksum mismatch fails closed',
        () async {
      final targetFile = File('${tempDir.path}/corrupt_checksum.sqlite');

      // Valid SQLite header, but modified trailing payload
      final fakeBytes = Uint8List.fromList([
        ...DatabaseInstaller.sqliteHeaderBytes,
        ...List.filled(100, 0),
      ]);

      final corruptBundle = _MemoryAssetBundle({
        DatabaseInstaller.defaultAssetPath: ByteData.view(fakeBytes.buffer),
      });

      const installer = DatabaseInstaller(
        expectedSha256: DatabaseInstaller.canonicalDatabaseSha256,
      );

      expect(
        () => installer.ensureInstalled(
          targetFile: targetFile,
          assetBundle: corruptBundle,
        ),
        throwsA(isA<DatabaseInstallationException>()),
      );

      // Fail-closed: target file never created, temp file deleted
      expect(targetFile.existsSync(), isFalse);
      expect(File('${targetFile.path}.tmp').existsSync(), isFalse);
    });

    test('Scenario D3: 0-byte corrupt target file from interrupted crash is cleaned and repaired',
        () async {
      final targetFile = File('${tempDir.path}/empty.sqlite')..writeAsBytesSync([]);
      expect(targetFile.lengthSync(), 0);

      const installer = DatabaseInstaller();
      final status = await installer.ensureInstalled(
        targetFile: targetFile,
        assetBundle: createValidBundle(),
      );

      expect(status, DatabaseInstallationStatus.installedFresh);
      expect(targetFile.lengthSync(), DatabaseInstaller.canonicalDatabaseSizeBytes);
    });
  });
}
