import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/coverage/merge_coverage_command.dart';

void main() {
  late Directory temp;
  late StringBuffer err;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('merge_coverage');
    err = StringBuffer();
  });
  tearDown(() => temp.deleteSync(recursive: true));

  String report(String name, String lcov) =>
      (File('${temp.path}/$name')..writeAsStringSync(lcov)).path;

  String outputPath() => '${temp.path}/merged/lcov.info';

  test('AC-17: writes the merged report and exits 0', () {
    final first = report('1.info', 'SF:lib/a.dart\nDA:1,0\nend_of_record\n');
    final second = report('2.info', 'SF:lib/a.dart\nDA:1,2\nend_of_record\n');

    final code = mergeCoverage([outputPath(), first, second], err: err);

    expect(code, 0, reason: '$err');
    expect(
      File(outputPath()).readAsStringSync(),
      'SF:lib/a.dart\nDA:1,2\nLF:1\nLH:1\nend_of_record\n',
    );
  });

  test('AC-18: no inputs exits 1 and writes nothing', () {
    expect(mergeCoverage([outputPath()], err: err), 1);
    expect(mergeCoverage([], err: err), 1);
    expect('$err', contains('Usage'));
    expect(File(outputPath()).existsSync(), isFalse);
  });

  test('AC-18: a missing input exits 1, names it and writes nothing', () {
    final present = report('1.info', 'SF:lib/a.dart\nDA:1,1\nend_of_record\n');
    final missing = '${temp.path}/shard-2/lcov.info';

    expect(mergeCoverage([outputPath(), present, missing], err: err), 1);
    expect('$err', contains(missing));
    expect(File(outputPath()).existsSync(), isFalse);
  });
}
