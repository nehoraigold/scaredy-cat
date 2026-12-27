import 'dart:io';

import 'test_shard_files.dart';

const _usage = 'Usage: dart run tool/list_test_shard.dart <index> <total>';

/// Writes shard `<index>` of `<total>` (from [arguments]) of the test files
/// under [testRoot] to [out] on one line, and returns the exit code.
///
/// On bad arguments or an empty shard it writes the reason to [err] instead
/// and returns 1.
int listTestShard(
  List<String> arguments, {
  required Directory testRoot,
  required StringSink out,
  required StringSink err,
}) {
  final numbers = arguments.map(int.tryParse).toList();
  if (numbers.length != 2 || numbers.contains(null)) {
    err.writeln(_usage);
    return 1;
  }
  try {
    final files = testShardFiles(
      testRoot,
      index: numbers[0]!,
      total: numbers[1]!,
    );
    out.writeln(files.join(' '));
    return 0;
  } on ArgumentError catch (error) {
    err.writeln('$error\n$_usage');
  } on StateError catch (error) {
    err.writeln(error.message);
  }
  return 1;
}
