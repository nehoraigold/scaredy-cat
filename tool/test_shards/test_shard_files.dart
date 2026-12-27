import 'dart:io';

/// Every `*_test.dart` file under [testRoot], sorted and `/`-separated, whose
/// position in that list modulo [total] equals [index].
///
/// Round-robin over the sorted list spreads neighbouring files, such as the
/// goldens in one folder, across shards. Each path starts with [testRoot]'s own
/// path, so a relative root gives paths `flutter test` accepts.
///
/// Throws an [ArgumentError] when [total] is below 1 or [index] is outside
/// `0..total-1`, and a [StateError] naming the shard when it gets no files, so
/// a bad scan can't make CI pass on no tests.
List<String> testShardFiles(
  Directory testRoot, {
  required int index,
  required int total,
}) {
  if (total < 1) {
    throw ArgumentError.value(total, 'total', 'must be at least 1');
  }
  RangeError.checkValueInInterval(index, 0, total - 1, 'index');
  final files = _testFiles(testRoot);
  final shard = [
    for (var position = index; position < files.length; position += total)
      files[position],
  ];
  if (shard.isEmpty) {
    throw StateError(
      'Shard $index of $total has no test files in ${testRoot.path}',
    );
  }
  return shard;
}

List<String> _testFiles(Directory testRoot) {
  if (!testRoot.existsSync()) return const [];
  return testRoot
      .listSync(recursive: true, followLinks: false)
      .whereType<File>()
      .map((file) => file.path.replaceAll(r'\', '/'))
      .where((path) => path.endsWith('_test.dart'))
      .toList()
    ..sort();
}
