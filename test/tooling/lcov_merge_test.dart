import 'package:flutter_test/flutter_test.dart';

import '../../tool/coverage/lcov_merge.dart';
import '../../tool/coverage/lcov_summary.dart';

String _record(String source, List<String> lineData) =>
    'SF:$source\n${lineData.join('\n')}\nend_of_record\n';

List<String> _lines(String lcov) =>
    lcov.split('\n').where((line) => line.isNotEmpty).toList();

void main() {
  test('AC-13: one record per file, with hit counts summed', () {
    final merged = mergeLcov([
      _record('lib/a.dart', ['DA:1,1', 'DA:2,0']),
      _record('lib/a.dart', ['DA:1,0', 'DA:2,3']),
    ]);

    expect(_lines(merged), [
      'SF:lib/a.dart',
      'DA:1,1',
      'DA:2,3',
      'LF:2',
      'LH:2',
      'end_of_record',
    ]);
  });

  test('AC-14: disjoint files each appear once, unchanged', () {
    final merged = mergeLcov([
      _record('lib/a.dart', ['DA:1,2']),
      _record('lib/b.dart', ['DA:4,0', 'DA:5,1']),
    ]);

    expect(_lines(merged), [
      'SF:lib/a.dart',
      'DA:1,2',
      'LF:1',
      'LH:1',
      'end_of_record',
      'SF:lib/b.dart',
      'DA:4,0',
      'DA:5,1',
      'LF:2',
      'LH:1',
      'end_of_record',
    ]);
  });

  test('AC-15: a line in only one report keeps its count, even 0', () {
    final merged = mergeLcov([
      _record('lib/a.dart', ['DA:1,1', 'DA:7,0']),
      _record('lib/a.dart', ['DA:1,1', 'DA:9,4']),
    ]);

    expect(merged, contains('DA:1,2\n'));
    expect(merged, contains('DA:7,0\n'));
    expect(merged, contains('DA:9,4\n'));
    expect(merged, contains('LF:3\nLH:2\n'));
  });

  test('AC-16: a file in 3 reports counts its distinct lines once', () {
    final report = _record('lib/a.dart', ['DA:1,1', 'DA:2,0', 'DA:3,1']);

    final summary = LcovSummary.parse(mergeLcov([report, report, report]));

    expect(summary.linesFound, 3);
    expect(summary.linesHit, 2);
    expect(LcovSummary.parse(report * 3).linesFound, 9);
  });

  group('AC-16b: odd input', () {
    test('malformed DA lines are dropped', () {
      final merged = mergeLcov([
        _record('lib/a.dart', ['DA:x,1', 'DA:3', 'DA:4,1']),
      ]);

      expect(_lines(merged), contains('DA:4,1'));
      expect(merged, isNot(contains('DA:x')));
      expect(merged, isNot(contains('DA:3\n')));
      expect(merged, contains('LF:1\n'));
    });

    test('a missing end_of_record still starts a new record at SF', () {
      final merged = mergeLcov([
        'SF:lib/a.dart\nDA:1,1\nSF:lib/b.dart\nDA:2,0',
      ]);

      expect(merged, contains('SF:lib/a.dart\nDA:1,1\nLF:1\nLH:1\n'));
      expect(merged, contains('SF:lib/b.dart\nDA:2,0\nLF:1\nLH:0\n'));
    });

    test('blank input and no reports give an empty report', () {
      expect(mergeLcov(['', '\n']), isEmpty);
      expect(mergeLcov([]), isEmpty);
    });

    test('CRLF parses like LF', () {
      final lf = _record('lib/a.dart', ['DA:1,1', 'DA:2,0']);

      expect(mergeLcov([lf.replaceAll('\n', '\r\n')]), mergeLcov([lf]));
    });

    test('DA lines before any SF are dropped', () {
      expect(mergeLcov(['DA:1,1\n']), isEmpty);
    });
  });
}
