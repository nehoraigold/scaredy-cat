import 'dart:io';

import 'test_shards/list_test_shard_command.dart';

/// Prints one CI shard's test files on one line, for `flutter test --coverage`.
/// The index is zero-based, matching `strategy.job-index`.
void main(List<String> arguments) {
  exitCode = listTestShard(
    arguments,
    testRoot: Directory('test'),
    out: stdout,
    err: stderr,
  );
}
