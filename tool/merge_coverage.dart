import 'dart:io';

import 'coverage/merge_coverage_command.dart';

/// Merges the test shards' lcov reports into one, for the coverage gate:
/// `dart run tool/merge_coverage.dart <output> <input>...`.
void main(List<String> arguments) {
  exitCode = mergeCoverage(arguments, err: stderr);
}
