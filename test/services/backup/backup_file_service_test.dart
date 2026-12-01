import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/data/database/drift/noor_database.dart';
import 'package:noor/services/backup/backup_file_service.dart';
import 'package:noor/services/backup/backup_restore_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NoorDatabase db;
  late Directory tempDir;
  late BackupRestoreService backupService;
  late BackupFileService fileService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    db = NoorDatabase.forTesting(NativeDatabase.memory());
    tempDir = await Directory.systemTemp.createTemp('noor_backup_file_test_');

    backupService = BackupRestoreService(db, prefs: prefs);
    fileService = BackupFileService(
      backupService,
      getBaseDirectory: () async => tempDir,
    );
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('BackupFileService', () {
    test('generateBackupFileName produces timestamped json filename', () {
      final fixedTime = DateTime(2026, 10, 15, 14, 30, 45);
      final name = BackupFileService.generateBackupFileName(fixedTime);
      expect(name, 'noor_backup_20261015_143045.json');
    });

    test('exportToFile writes atomic JSON backup to local backup directory', () async {
      // Seed some test data
      await db.into(db.tasbeehCounters).insert(
            TasbeehCountersCompanion.insert(
              label: 'Alhamdulillah',
              count: const Value(33),
            ),
          );

      final exportedFile = await fileService.exportToFile(
        timestamp: DateTime(2026, 10, 15, 12, 0, 0),
      );

      expect(await exportedFile.exists(), isTrue);
      expect(exportedFile.path.endsWith('noor_backup_20261015_120000.json'), isTrue);

      final content = await exportedFile.readAsString();
      final map = jsonDecode(content) as Map<String, dynamic>;
      expect(map['format'], 'noor_backup');
      expect(map['version'], 2);
      final tasbeehList = (map['tasbeehCounters'] as List).cast<Map<String, dynamic>>();
      expect(tasbeehList.length, 1);
      expect(tasbeehList.first['label'], 'Alhamdulillah');
      expect(tasbeehList.first['count'], 33);
    });

    test('listLocalBackups sorts backups newest first', () async {
      final backupsDir = await fileService.getBackupsDirectory();

      final file1 = File('${backupsDir.path}${Platform.pathSeparator}noor_backup_20261010_100000.json');
      await file1.writeAsString('{"format":"noor_backup","version":1}');
      await file1.setLastModified(DateTime(2026, 10, 10, 10, 0, 0));

      final file2 = File('${backupsDir.path}${Platform.pathSeparator}noor_backup_20261015_120000.json');
      await file2.writeAsString('{"format":"noor_backup","version":1}');
      await file2.setLastModified(DateTime(2026, 10, 15, 12, 0, 0));

      final list = await fileService.listLocalBackups();
      expect(list.length, 2);
      expect(list.first.path, file2.path);
      expect(list.last.path, file1.path);
    });

    test('restoreFromFile restores valid JSON file successfully', () async {
      final backupsDir = await fileService.getBackupsDirectory();
      final backupFile = File('${backupsDir.path}${Platform.pathSeparator}valid_backup.json');

      final validData = <String, dynamic>{
        'format': 'noor_backup',
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'bookmarks': <Map<String, dynamic>>[],
        'tasbeehCounters': <Map<String, dynamic>>[
          {
            'label': 'Astaghfirullah',
            'count': 100,
            'targetCount': 100,
            'lastResetAt': DateTime.now().toIso8601String(),
          }
        ],
        'khatmahProgress': <Map<String, dynamic>>[],
        'appSettings': null,
        'notificationPreferences': <Map<String, dynamic>>[],
        'worshipRecords': <Map<String, dynamic>>[],
      };

      await backupFile.writeAsString(jsonEncode(validData));

      final result = await fileService.restoreFromFile(backupFile);
      expect(result.success, isTrue);
      expect(result.tasbeehCount, 1);

      final rows = await db.select(db.tasbeehCounters).get();
      expect(rows.any((r) => r.label == 'Astaghfirullah' && r.count == 100), isTrue);
    });

    test('restoreFromFile returns error for non-existent file', () async {
      final nonExistent = File('${tempDir.path}/missing.json');
      final result = await fileService.restoreFromFile(nonExistent);
      expect(result.success, isFalse);
      expect(result.errorMessage, contains('does not exist'));
    });

    test('restoreFromFile returns error for malformed JSON file', () async {
      final corruptFile = File('${tempDir.path}/corrupt.json');
      await corruptFile.writeAsString('NOT VALID JSON {{{');

      final result = await fileService.restoreFromFile(corruptFile);
      expect(result.success, isFalse);
      expect(result.errorMessage, isNotNull);
    });

    test('fail-closed guard blocks export and restore when recovery is required', () async {
      final prefs = await SharedPreferences.getInstance();
      // Put a failed recovery journal in prefs
      await prefs.setString(
        'noor_backup_restore_journal_v1',
        jsonEncode({
          'status': 'in_progress',
          'timestamp': DateTime.now().toIso8601String(),
          'sqliteSnapshot': {'bookmarks': <Map<String, dynamic>>[]},
        }),
      );

      final failedService = BackupRestoreService(
        db,
        prefs: prefs,
        onSqliteRollbackHook: () async => throw Exception('Rollback failed'),
      );
      final guardedFileService = BackupFileService(
        failedService,
        getBaseDirectory: () async => tempDir,
      );

      expect(
        () => guardedFileService.exportToFile(),
        throwsA(isA<RecoveryRequiredException>()),
      );

      final validFile = File('${tempDir.path}/some_backup.json');
      await validFile.writeAsString('{"format":"noor_backup"}');

      expect(
        () => guardedFileService.restoreFromFile(validFile),
        throwsA(isA<RecoveryRequiredException>()),
      );
    });

    group('Native System Document Picker (Android SAF & iOS UIDocumentPicker)', () {
      const channel = MethodChannel('org.noor.noor/backup_saf');

      test('exportViaSystemPicker returns target document path/URI on success', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'saveBackupDocument') {
            final args = call.arguments as Map;
            expect(args['fileName'], isNotNull);
            expect(args['content'], isNotNull);
            return 'content://com.android.providers.downloads.documents/document/123';
          }
          return null;
        });

        final result = await fileService.exportViaSystemPicker();
        expect(result, 'content://com.android.providers.downloads.documents/document/123');

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      test('exportViaSystemPicker returns null when user cancels picker', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'saveBackupDocument') {
            return null; // user dismissed/cancelled picker
          }
          return null;
        });

        final result = await fileService.exportViaSystemPicker();
        expect(result, isNull);

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      test('exportViaSystemPicker returns null gracefully on platform write error', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'saveBackupDocument') {
            throw PlatformException(code: 'WRITE_ERROR', message: 'Storage IO error');
          }
          return null;
        });

        final result = await fileService.exportViaSystemPicker();
        expect(result, isNull);

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      test('pickJsonViaSystemPicker returns json string when user selects document', () async {
        const testJson = '{"format":"noor_backup","version":1,"bookmarks":[]}';
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'openBackupDocument') {
            return testJson;
          }
          return null;
        });

        final result = await fileService.pickJsonViaSystemPicker();
        expect(result, testJson);

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      test('pickJsonViaSystemPicker returns null when user cancels selection', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'openBackupDocument') {
            return null; // user cancelled
          }
          return null;
        });

        final result = await fileService.pickJsonViaSystemPicker();
        expect(result, isNull);

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      test('pickJsonViaSystemPicker returns null gracefully on platform read error', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'openBackupDocument') {
            throw PlatformException(code: 'READ_ERROR', message: 'Cannot read file');
          }
          return null;
        });

        final result = await fileService.pickJsonViaSystemPicker();
        expect(result, isNull);

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });
    });
  });
}
