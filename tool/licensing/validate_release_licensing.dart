import 'dart:io';

import 'package:noor/core/licensing/release_licensing_gate.dart';
import 'package:path/path.dart' as p;

/// Command line entry point for pre-release licensing validation.
/// Usage:
///   dart run tool/licensing/validate_release_licensing.dart [--mode=release|debug] [--manifest=path]
void main(List<String> args) {
  bool isRelease = true;
  String? manifestPath;
  String? rootDir;

  for (final arg in args) {
    if (arg == '--mode=debug' || arg == '--debug') {
      isRelease = false;
    } else if (arg == '--mode=release' || arg == '--release') {
      isRelease = true;
    } else if (arg.startsWith('--manifest=')) {
      manifestPath = arg.substring('--manifest='.length);
    } else if (arg.startsWith('--root=')) {
      rootDir = arg.substring('--root='.length);
    }
  }

  // Default paths relative to tool script location
  final currentScript = File(Platform.script.toFilePath());
  final defaultRoot = currentScript.parent.parent.parent.path;
  final effectiveRoot = rootDir ?? defaultRoot;
  final effectiveManifest = File(
    manifestPath ?? p.join(effectiveRoot, 'licenses', 'content-sources.json'),
  );

  stdout.writeln('Checking NOOR Release Licensing Gate...');
  stdout.writeln('  Manifest: ${effectiveManifest.path}');
  stdout.writeln('  Build Mode: ${isRelease ? "RELEASE / STORE" : "DEBUG / DEVELOPMENT"}');
  stdout.writeln();

  final result = ReleaseLicensingGate.validateFile(
    effectiveManifest,
    rootDirectoryPath: effectiveRoot,
    isReleaseBuild: isRelease,
  );

  stdout.write(result.generateDiagnosticReport());

  if (result.isBlocked) {
    exit(1);
  } else {
    exit(0);
  }
}
