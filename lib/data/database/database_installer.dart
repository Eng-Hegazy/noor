import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'seed_content_updater.dart';

/// Result status of a database installation attempt.
enum DatabaseInstallationStatus {
  /// The database asset was copied and installed for the first time.
  installedFresh,

  /// An existing valid database file was already present and left untouched
  /// to protect all user data (bookmarks, progress, preferences, etc.).
  alreadyInstalled,
}

/// Thrown when an installation or verification error occurs.
class DatabaseInstallationException implements Exception {
  const DatabaseInstallationException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() {
    if (cause != null) {
      return 'DatabaseInstallationException: $message (Caused by: $cause)';
    }
    return 'DatabaseInstallationException: $message';
  }
}

/// Service responsible for the safe, atomic, offline-first installation
/// of the pre-populated content database ([noor.sqlite]) on first launch.
///
/// Guarantees:
/// - **Zero network dependency**: completely offline, loads only from bundled assets.
/// - **Non-destructive**: never overwrites an existing database containing user data.
/// - **Atomic & fail-closed**: writes to a temporary staging file, validates the SQLite
///   header and checksum, and atomically renames. Incomplete or corrupted copies
///   are discarded without touching the target destination.
/// - **Idempotent**: safe to call multiple times without side effects.
class DatabaseInstaller {
  const DatabaseInstaller({
    this.assetPath = defaultAssetPath,
    this.expectedSha256 = canonicalDatabaseSha256,
    this.expectedSizeBytes = canonicalDatabaseSizeBytes,
  });

  /// Default asset location declared in pubspec.yaml.
  static const String defaultAssetPath = 'assets/database/noor.sqlite';

  /// Standard SQLite filename inside the application documents directory.
  static const String defaultDatabaseFileName = 'noor.sqlite';

  /// Canonical SHA-256 hash of the Tanzil-imported noor.sqlite seed database.
  static const String canonicalDatabaseSha256 =
      'f984228cdafe3311b60d9ef26b1f5eb0c45d131d269ee74afa5aab3a6efa8368';

  /// Canonical file size of the seed database in bytes.
  static const int canonicalDatabaseSizeBytes = 2510848;

  /// Expected SQLite format 3 header (first 16 bytes: "SQLite format 3\x00").
  static const List<int> sqliteHeaderBytes = <int>[
    0x53, 0x51, 0x4C, 0x69, 0x74, 0x65, 0x20, 0x66,
    0x6F, 0x72, 0x6D, 0x61, 0x74, 0x20, 0x33, 0x00,
  ];

  final String assetPath;
  final String? expectedSha256;
  final int? expectedSizeBytes;

  /// Ensures that [targetFile] is installed and ready for [NoorDatabase].
  ///
  /// If [targetFile] exists and has non-zero size, it is left completely
  /// untouched to guarantee user data preservation.
  ///
  /// If [targetFile] does not exist (fresh launch), the bundled asset is
  /// loaded via [assetBundle] (defaults to [rootBundle]), validated, and
  /// atomically copied into [targetFile].
  static Future<DatabaseInstallationStatus>? _activeInstallation;

  Future<DatabaseInstallationStatus> ensureInstalled({
    required File targetFile,
    AssetBundle? assetBundle,
  }) async {
    if (_activeInstallation != null) {
      return _activeInstallation!;
    }
    final future = _installInternal(
      targetFile: targetFile,
      assetBundle: assetBundle,
    );
    _activeInstallation = future;
    try {
      return await future;
    } finally {
      _activeInstallation = null;
    }
  }

  Future<DatabaseInstallationStatus> _installInternal({
    required File targetFile,
    AssetBundle? assetBundle,
  }) async {
    // 1. Check if an application database already exists
    if (await targetFile.exists()) {
      final length = await targetFile.length();
      if (length > 0) {
        // Database already exists with content and potential user state.
        // DO NOT OVERWRITE.
        // Ensure installed seed hash is recorded so subsequent seed syncs take the instant fast-path.
        try {
          final prefs = await SharedPreferences.getInstance();
          if (!prefs.containsKey(SeedContentUpdater.defaultInstalledSeedHashKey)) {
            await prefs.setString(
              SeedContentUpdater.defaultInstalledSeedHashKey,
              expectedSha256 ?? canonicalDatabaseSha256,
            );
          }
        } catch (_) {}
        return DatabaseInstallationStatus.alreadyInstalled;
      } else {
        // File exists but is empty (0 bytes) from an interrupted process.
        // Clean it up before fresh installation.
        await targetFile.delete();
      }
    }

    // 2. Ensure destination directory exists
    final parentDir = targetFile.parent;
    if (!await parentDir.exists()) {
      await parentDir.create(recursive: true);
    }

    final bundle = assetBundle ?? rootBundle;
    final ByteData assetData;
    try {
      assetData = await bundle.load(assetPath);
    } catch (e) {
      throw DatabaseInstallationException(
        'Failed to load bundled database asset from "$assetPath"',
        e,
      );
    }

    // 3. Prepare unique temporary staging file for atomic installation
    final tempFile = File('${targetFile.path}.${DateTime.now().microsecondsSinceEpoch}.tmp');

    try {
      final bytes = assetData.buffer.asUint8List(
        assetData.offsetInBytes,
        assetData.lengthInBytes,
      );

      // Verify SQLite header of asset data before writing
      if (!_isValidSqliteHeader(bytes)) {
        throw const DatabaseInstallationException(
          'Bundled database asset has an invalid SQLite header.',
        );
      }

      // Verify checksum of asset bytes if expectedSha256 is configured
      if (expectedSha256 != null) {
        final actualHash = sha256.convert(bytes).toString().toLowerCase();
        if (actualHash != expectedSha256!.toLowerCase()) {
          throw DatabaseInstallationException(
            'Bundled database asset checksum mismatch. Expected: $expectedSha256, actual: $actualHash',
          );
        }
      }

      // Write to temporary file
      await tempFile.writeAsBytes(bytes, flush: true);

      // Validate the written temporary file
      final tempSize = await tempFile.length();
      if (tempSize != bytes.length) {
        throw DatabaseInstallationException(
          'Written temporary file size mismatch: $tempSize bytes written, expected ${bytes.length}',
        );
      }

      // Ensure destination directory exists
      if (!await targetFile.parent.exists()) {
        await targetFile.parent.create(recursive: true);
      }

      // Promote temporary file to final target destination (atomic rename with copy fallback)
      try {
        await tempFile.rename(targetFile.path);
      } catch (_) {
        await tempFile.copy(targetFile.path);
      }

      if (await tempFile.exists()) {
        await tempFile.delete();
      }

      // Also clean up any legacy .tmp files if present
      // Record installed seed hash so SeedContentUpdater knows this version is installed
      try {
        final prefs = await SharedPreferences.getInstance();
        final finalHash = expectedSha256 ?? sha256.convert(bytes).toString().toLowerCase();
        await prefs.setString(SeedContentUpdater.defaultInstalledSeedHashKey, finalHash);
      } catch (_) {
        // Ignored if SharedPreferences is not configured in test environments
      }

      return DatabaseInstallationStatus.installedFresh;
    } catch (e) {
      // Fail-closed guarantee: clean up any partial or invalid temporary file
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      final legacyTmp = File('${targetFile.path}.tmp');
      if (await legacyTmp.exists()) {
        await legacyTmp.delete();
      }
      if (e is DatabaseInstallationException) {
        rethrow;
      }
      throw DatabaseInstallationException(
        'Failed to install database to "${targetFile.path}"',
        e,
      );
    }
  }

  /// Verifies whether the first 16 bytes match the SQLite format 3 magic header.
  static bool _isValidSqliteHeader(Uint8List bytes) {
    if (bytes.length < 16) {
      return false;
    }
    for (int i = 0; i < 16; i++) {
      if (bytes[i] != sqliteHeaderBytes[i]) {
        return false;
      }
    }
    return true;
  }
}
