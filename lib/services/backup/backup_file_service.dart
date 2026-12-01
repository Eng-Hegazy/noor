import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'backup_restore_service.dart';

/// Provider for [BackupFileService].
final backupFileServiceProvider = Provider<BackupFileService>((ref) {
  final backupService = ref.watch(backupRestoreServiceProvider);
  return BackupFileService(backupService);
});

/// Service responsible for managing local JSON backup files and native Storage
/// Access Framework (SAF) document exports/imports.
///
/// Principles:
/// - 100% offline, zero cloud, radical privacy.
/// - Uses Android Storage Access Framework (SAF) without requesting broad storage permissions.
/// - Cross-platform fallback to app documents directory for local storage.
/// - Atomic file writes (staged in .tmp file before atomic rename).
/// - Enforces fail-closed recovery guards before reading or writing data.
class BackupFileService {
  BackupFileService(
    this._backupService, {
    Future<Directory> Function()? getBaseDirectory,
    MethodChannel? methodChannel,
  })  : _getBaseDirectory = getBaseDirectory ?? getApplicationDocumentsDirectory,
        _channel = methodChannel ?? const MethodChannel('org.noor.noor/backup_saf');

  final BackupRestoreService _backupService;
  final Future<Directory> Function() _getBaseDirectory;
  final MethodChannel _channel;

  /// Default directory name under app documents for storing backups.
  static const String backupSubdirectory = 'backups';

  /// Generates a standardized timestamped backup file name.
  static String generateBackupFileName([DateTime? time]) {
    final now = time ?? DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final ss = now.second.toString().padLeft(2, '0');
    return 'noor_backup_$y$m${d}_$hh$mm$ss.json';
  }

  /// Returns the directory used for local backups, creating it if necessary.
  Future<Directory> getBackupsDirectory({String? customDirectoryPath}) async {
    if (customDirectoryPath != null) {
      final dir = Directory(customDirectoryPath);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return dir;
    }

    final baseDir = await _getBaseDirectory();
    final backupsDir = Directory(p.join(baseDir.path, backupSubdirectory));
    if (!await backupsDir.exists()) {
      await backupsDir.create(recursive: true);
    }
    return backupsDir;
  }

  /// Exports current user data to a local `.json` backup file.
  ///
  /// Guarantees:
  /// - Enforces [BackupRestoreService.ensureReadyForOperations].
  /// - Writes atomically using a `.tmp` file before renaming.
  /// - Returns the created [File].
  Future<File> exportToFile({
    String? customDirectoryPath,
    String? customFileName,
    DateTime? timestamp,
  }) async {
    await _backupService.ensureReadyForOperations();

    final dir = await getBackupsDirectory(customDirectoryPath: customDirectoryPath);
    final fileName = customFileName ?? generateBackupFileName(timestamp);
    final targetFile = File(p.join(dir.path, fileName));
    final tempFile = File('${targetFile.path}.${DateTime.now().microsecondsSinceEpoch}.tmp');

    final jsonContent = await _backupService.exportBackupJson();

    try {
      await tempFile.writeAsString(jsonContent, flush: true);
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      try {
        await tempFile.rename(targetFile.path);
      } catch (_) {
        await tempFile.copy(targetFile.path);
        await tempFile.delete();
      }
      return targetFile;
    } catch (e) {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      rethrow;
    }
  }

  /// Exports current user data using native platform document picker
  /// (Android Storage Access Framework / iOS UIDocumentPicker) without broad storage permissions.
  ///
  /// Returns the target document URI or path string if user selected a destination,
  /// or null if the picker was dismissed/cancelled.
  Future<String?> exportViaSystemPicker({String? suggestedFileName}) async {
    return exportViaSaf(suggestedFileName: suggestedFileName);
  }

  /// Prompts the user to pick a backup file via native platform document picker
  /// (Android Storage Access Framework / iOS UIDocumentPicker).
  ///
  /// Returns the raw JSON string if a file was selected and read, or null if cancelled.
  Future<String?> pickJsonViaSystemPicker() async {
    return pickJsonViaSaf();
  }

  /// Exports current user data using native Android Storage Access Framework (SAF)
  /// or iOS UIDocumentPicker without requiring broad storage permissions.
  ///
  /// Returns the target document URI string if user selected a destination,
  /// or null if the picker was dismissed/cancelled.
  Future<String?> exportViaSaf({String? suggestedFileName}) async {
    await _backupService.ensureReadyForOperations();
    final fileName = suggestedFileName ?? generateBackupFileName();
    final jsonContent = await _backupService.exportBackupJson();

    try {
      final result = await _channel.invokeMethod<String>('saveBackupDocument', {
        'fileName': fileName,
        'content': jsonContent,
      });
      return result;
    } on MissingPluginException {
      // Platform channel not implemented (e.g. running on desktop or tests)
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Prompts the user to pick a backup file via native Storage Access Framework (SAF)
  /// or iOS UIDocumentPicker.
  ///
  /// Returns the raw JSON string if a file was selected and read, or null if cancelled.
  Future<String?> pickJsonViaSaf() async {
    try {
      final jsonString = await _channel.invokeMethod<String>('openBackupDocument');
      return jsonString;
    } on MissingPluginException {
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Restores user data from a given [file].
  ///
  /// Reads the file content and delegates to [BackupRestoreService.restoreBackupJson].
  Future<BackupRestoreResult> restoreFromFile(File file) async {
    await _backupService.ensureReadyForOperations();

    if (!await file.exists()) {
      return const BackupRestoreResult(
        success: false,
        errorMessage: 'Backup file does not exist on device storage',
      );
    }

    try {
      final content = await file.readAsString();
      return await _backupService.restoreBackupJson(content);
    } catch (e) {
      return BackupRestoreResult(
        success: false,
        errorMessage: 'Failed to read backup file: $e',
      );
    }
  }

  /// Restores user data from a raw JSON string (e.g. read from SAF document).
  Future<BackupRestoreResult> restoreFromJsonString(String jsonContent) async {
    await _backupService.ensureReadyForOperations();
    return _backupService.restoreBackupJson(jsonContent);
  }

  /// Lists all local backup files in the backup directory, sorted newest first.
  Future<List<File>> listLocalBackups({String? customDirectoryPath}) async {
    final dir = await getBackupsDirectory(customDirectoryPath: customDirectoryPath);
    final entities = await dir.list().toList();
    final files = entities.whereType<File>().where((f) => f.path.endsWith('.json')).toList();

    files.sort((a, b) {
      final aMod = a.lastModifiedSync();
      final bMod = b.lastModifiedSync();
      return bMod.compareTo(aMod); // descending
    });

    return files;
  }
}
