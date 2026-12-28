import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/test_shards/test_shard_files.dart';

const _nestedTree = [
  'a_test.dart',
  'b/c_test.dart',
  'b/d/e_test.dart',
  'f_test.dart',
  'g/h_test.dart',
  'g/i_test.dart',
  'j_test.dart',
];

void main() {
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('test_shards'));
  tearDown(() => temp.deleteSync(recursive: true));

  void write(Iterable<String> paths) {
    for (final path in paths) {
      File('${temp.path}/$path').createSync(recursive: true);
    }
  }

  List<String> shard(int index, int total) =>
      testShardFiles(temp, index: index, total: total);

  String relative(String path) =>
      path.substring(temp.path.replaceAll(r'\', '/').length + 1);

  test('AC-1: shards are disjoint and together hold every test file', () {
    write(_nestedTree);

    final shards = [for (var index = 0; index < 3; index++) shard(index, 3)];
    final all = shards.expand((files) => files).map(relative).toList();

    expect(all, unorderedEquals(_nestedTree));
    expect(all.toSet(), hasLength(all.length));
  });

  test('AC-2: paths are sorted, slash-separated and stable', () {
    write(_nestedTree);

    final first = shard(0, 1);

    expect(first, [...first]..sort());
    expect(first.every((path) => !path.contains(r'\')), isTrue);
    expect(first.map(relative), contains('b/d/e_test.dart'));
    expect(shard(0, 1), first);
  });

  test('AC-3: files are dealt round-robin over the sorted list', () {
    write(['a', 'b', 'c', 'd', 'e'].map((name) => '${name}_test.dart'));

    expect(shard(0, 2).map(relative), [
      'a_test.dart',
      'c_test.dart',
      'e_test.dart',
    ]);
    expect(shard(1, 2).map(relative), ['b_test.dart', 'd_test.dart']);
  });

  test('AC-4: only *_test.dart files are listed, in any subfolder', () {
    write([
      'helper.dart',
      'foo_test.dart.bak',
      'fakes/fake_clock.dart',
      'sub/deeper/real_test.dart',
    ]);

    expect(shard(0, 1).map(relative), ['sub/deeper/real_test.dart']);
  });

  test('AC-5: a single shard holds every test file', () {
    write(_nestedTree);

    expect(shard(0, 1).map(relative), [..._nestedTree]..sort());
  });

  test('AC-6: the real test folder splits into full, disjoint shards', () {
    final root = Directory('test');
    final everyFile = testShardFiles(root, index: 0, total: 1);

    for (var total = 1; total <= 5; total++) {
      final shards = [
        for (var index = 0; index < total; index++)
          testShardFiles(root, index: index, total: total),
      ];
      final all = shards.expand((files) => files).toList();

      expect(shards.every((files) => files.isNotEmpty), isTrue);
      expect(all, unorderedEquals(everyFile), reason: 'total $total');
      expect(all.toSet(), hasLength(all.length), reason: 'total $total');
    }
    expect(everyFile, contains('test/tooling/test_shard_files_test.dart'));
  });

  test('AC-7: an invalid total or index throws ArgumentError', () {
    write(_nestedTree);

    expect(() => shard(0, 0), throwsArgumentError);
    expect(() => shard(0, -1), throwsArgumentError);
    expect(() => shard(-1, 2), throwsArgumentError);
    expect(() => shard(2, 2), throwsArgumentError);
  });

  test('AC-8: an empty shard throws a StateError naming it', () {
    write(['a_test.dart', 'b_test.dart']);

    expect(
      () => shard(2, 3),
      throwsA(
        isA<StateError>().having((e) => e.message, 'message', contains('2')),
      ),
    );
  });

  test('AC-9: an empty or missing folder fails instead of passing', () {
    final missing = Directory('${temp.path}/missing');

    expect(() => shard(0, 1), throwsStateError);
    expect(() => testShardFiles(missing, index: 0, total: 1), throwsStateError);
  });
}
