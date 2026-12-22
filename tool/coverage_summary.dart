import 'dart:io';

class CoverageSummary {
  const CoverageSummary({required this.linesFound, required this.linesHit});

  final int linesFound;
  final int linesHit;

  double get percentage => linesFound == 0 ? 0 : linesHit * 100 / linesFound;
}

CoverageSummary summarizeLcov(Iterable<String> lines) {
  final coveredByFile = <String, Map<int, bool>>{};
  String? source;

  for (final rawLine in lines) {
    final line = rawLine.trim();

    if (line.startsWith('SF:')) {
      source = line.substring(3);
      continue;
    }

    if (line == 'end_of_record') {
      source = null;
      continue;
    }

    if (!line.startsWith('DA:')) {
      continue;
    }

    if (source == null || source.isEmpty) {
      throw const FormatException('Line coverage entry has no source file.');
    }

    final fields = line.substring(3).split(',');

    if (fields.length < 2) {
      throw FormatException('Invalid coverage entry: $line');
    }

    final lineNumber = int.tryParse(fields[0]);
    final hits = int.tryParse(fields[1]);

    if (lineNumber == null || lineNumber <= 0 || hits == null || hits < 0) {
      throw FormatException('Invalid coverage entry: $line');
    }

    final sourceLines = coveredByFile.putIfAbsent(source, () => <int, bool>{});

    sourceLines[lineNumber] = (sourceLines[lineNumber] ?? false) || hits > 0;
  }

  var found = 0;
  var hit = 0;

  for (final sourceLines in coveredByFile.values) {
    found += sourceLines.length;
    hit += sourceLines.values.where((covered) => covered).length;
  }

  if (found == 0) {
    throw const FormatException('No line coverage data found.');
  }

  return CoverageSummary(linesFound: found, linesHit: hit);
}

void main(List<String> args) {
  if (args.length > 1) {
    stderr.writeln('Usage: dart run tool/coverage_summary.dart [lcov-file]');
    exitCode = 1;
    return;
  }

  final path = args.isEmpty ? 'coverage/lcov.info' : args.single;

  try {
    final summary = summarizeLcov(File(path).readAsLinesSync());

    stdout.writeln('Coverage summary');
    stdout.writeln('Lines found: ${summary.linesFound}');
    stdout.writeln('Lines hit: ${summary.linesHit}');
    stdout.writeln('Line coverage: ${summary.percentage.toStringAsFixed(2)}%');
  } on FileSystemException catch (error) {
    stderr.writeln('Unable to read coverage file: ${error.message}');
    exitCode = 1;
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = 1;
  }
}
