import 'dart:io';

import 'lcov_merge.dart';

const _usage =
    'Usage: dart run tool/merge_coverage.dart <output> <input> [<input>...]';

/// Merges the lcov reports named after the output path in [arguments] into
/// that output file, and returns the exit code.
///
/// Returns 1 without writing anything, with the reason on [err], when no input
/// is given or an input doesn't exist, so a missing shard report fails CI.
int mergeCoverage(List<String> arguments, {required StringSink err}) {
  if (arguments.length < 2) {
    err.writeln(_usage);
    return 1;
  }
  final inputs = arguments.skip(1).map(File.new).toList();
  final missing = inputs.where((file) => !file.existsSync()).toList();
  if (missing.isNotEmpty) {
    for (final file in missing) {
      err.writeln('Coverage report not found: ${file.path}');
    }
    return 1;
  }
  final merged = mergeLcov(inputs.map((file) => file.readAsStringSync()));
  File(arguments.first)
    ..createSync(recursive: true)
    ..writeAsStringSync(merged);
  return 0;
}
