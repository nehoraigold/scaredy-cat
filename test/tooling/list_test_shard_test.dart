import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/test_shards/list_test_shard_command.dart';

void main() {
  late Directory temp;
  late StringBuffer out;
  late StringBuffer err;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('list_test_shard');
    out = StringBuffer();
    err = StringBuffer();
    for (final name in ['a', 'b', 'c']) {
      File('${temp.path}/${name}_test.dart').createSync();
    }
  });
  tearDown(() => temp.deleteSync(recursive: true));

  int run(List<String> arguments) =>
      listTestShard(arguments, testRoot: temp, out: out, err: err);

  test('AC-10: prints the shard on one line and exits 0', () {
    final root = temp.path.replaceAll(r'\', '/');

    expect(run(['0', '2']), 0);
    expect('$out', '$root/a_test.dart $root/c_test.dart\n');
    expect('$err', isEmpty);
  });

  for (final arguments in [
    <String>[],
    ['0'],
    ['0', '2', '3'],
    ['x', '2'],
    ['0', '1.5'],
    ['0', '0'],
    ['2', '2'],
    ['-1', '2'],
  ]) {
    test('AC-11: arguments $arguments exit 1 with a message on stderr', () {
      expect(run(arguments), 1);
      expect('$out', isEmpty);
      expect('$err', isNotEmpty);
    });
  }

  test('AC-12: an empty shard exits 1 and names the index', () {
    expect(run(['3', '4']), 1);
    expect('$out', isEmpty);
    expect('$err', contains('Shard 3 of 4'));
  });
}
