import 'package:flutter_test/flutter_test.dart';

import '../../tool/coverage_summary.dart';

void main() {
  group('summarizeLcov', () {
    test('calculates combined coverage across source files', () {
      final summary = summarizeLcov([
        'SF:lib/first.dart',
        'DA:10,1',
        'DA:11,0',
        'end_of_record',
        'SF:lib/second.dart',
        'DA:5,2',
        'DA:6,1',
        'end_of_record',
      ]);

      expect(summary.linesFound, 4);
      expect(summary.linesHit, 3);
      expect(summary.percentage, 75);
    });

    test('counts repeated source lines only once', () {
      final summary = summarizeLcov([
        'SF:lib/example.dart',
        'DA:10,0',
        'DA:11,3',
        'end_of_record',
        'SF:lib/example.dart',
        'DA:10,1',
        'DA:11,0',
        'DA:12,0',
        'end_of_record',
      ]);

      expect(summary.linesFound, 3);
      expect(summary.linesHit, 2);
      expect(summary.percentage, closeTo(66.6667, 0.001));
    });

    test('returns zero percent when no lines are covered', () {
      final summary = summarizeLcov([
        'SF:lib/example.dart',
        'DA:10,0',
        'DA:11,0',
        'end_of_record',
      ]);

      expect(summary.linesFound, 2);
      expect(summary.linesHit, 0);
      expect(summary.percentage, 0);
    });

    test('rejects an empty coverage report', () {
      expect(() => summarizeLcov([]), throwsA(isA<FormatException>()));
    });

    test('rejects malformed line coverage entries', () {
      expect(
        () => summarizeLcov(['SF:lib/example.dart', 'DA:10,invalid']),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects line coverage without a source file', () {
      expect(() => summarizeLcov(['DA:10,1']), throwsA(isA<FormatException>()));
    });
  });
}
