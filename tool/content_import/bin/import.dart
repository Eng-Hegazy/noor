import 'dart:io';

import '../src/pipeline_stage.dart';
import '../src/tanzil/tanzil_importer.dart';
import '../src/tanzil/tanzil_models.dart';

void main(List<String> arguments) async {
  String source = 'tanzil';
  String textFilePath = 'tool/content_import/data/quran-uthmani.txt';
  String metaFilePath = 'tool/content_import/data/quran-data.xml';
  String outputDbPath = 'tool/content_import/output/noor.sqlite';

  for (final arg in arguments) {
    if (arg.startsWith('--source=')) {
      source = arg.substring('--source='.length);
    } else if (arg.startsWith('--text-file=')) {
      textFilePath = arg.substring('--text-file='.length);
    } else if (arg.startsWith('--meta-file=')) {
      metaFilePath = arg.substring('--meta-file='.length);
    } else if (arg.startsWith('--output=')) {
      outputDbPath = arg.substring('--output='.length);
    } else if (arg == '--help' || arg == '-h') {
      stdout.writeln(
        'NOOR Content Import Pipeline CLI\n\n'
        'Usage: dart run tool/content_import/bin/import.dart [options]\n\n'
        'Options:\n'
        '  --source=<name>       Content source to import (default: tanzil)\n'
        '  --text-file=<path>    Path to Quran text file (default: tool/content_import/data/quran-uthmani.txt)\n'
        '  --meta-file=<path>    Path to Quran metadata file (default: tool/content_import/data/quran-data.xml)\n'
        '  --output=<path>       Path to output SQLite database (default: tool/content_import/output/noor.sqlite)\n'
        '  --help, -h            Show this help message',
      );
      exit(0);
    }
  }

  if (source.toLowerCase() != 'tanzil') {
    stderr.writeln(
      'Error: Unsupported source "$source". Currently only "tanzil" is supported.',
    );
    exit(1);
  }

  stdout.writeln('====================================================');
  stdout.writeln('NOOR Content Import Pipeline: Tanzil Arabic Quran');
  stdout.writeln('====================================================');
  stdout.writeln('Source: Tanzil Project (https://tanzil.net)');
  stdout.writeln('Text file: $textFilePath');
  stdout.writeln('Meta file: $metaFilePath');
  stdout.writeln('Target DB: $outputDbPath');
  stdout.writeln('');

  try {
    stdout.writeln('Starting import stages...');
    const importer = TanzilImporter();
    final result = await importer.run(
      textFilePath: textFilePath,
      metaFilePath: metaFilePath,
      outputDbPath: outputDbPath,
      provenance: TanzilSourceInfo.canonical,
    );

    stdout.writeln('');
    stdout.writeln('SUCCESS: Import completed and verified!');
    stdout.writeln('----------------------------------------------------');
    stdout.writeln('Database:    ${result.dbPath}');
    stdout.writeln('Surahs:      ${result.surahCount}');
    stdout.writeln('Ayahs:       ${result.ayahCount}');
    stdout.writeln('Source:      ${result.sourceName}');
    stdout.writeln('License:     ${result.license}');
    stdout.writeln('Text SHA256: ${result.sha256Text}');
    stdout.writeln('Meta SHA256: ${result.sha256Meta}');
    stdout.writeln('----------------------------------------------------');
    exit(0);
  } on PipelineValidationError catch (e) {
    stderr.writeln('');
    stderr.writeln('VALIDATION ERROR: Import aborted. Fail-closed guarantee enforced.');
    stderr.writeln(e.toString());
    exit(2);
  } catch (e, stack) {
    stderr.writeln('');
    stderr.writeln('UNEXPECTED ERROR: Import failed.');
    stderr.writeln('$e\n$stack');
    exit(3);
  }
}
