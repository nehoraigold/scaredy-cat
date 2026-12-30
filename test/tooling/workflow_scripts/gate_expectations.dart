import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'step_result.dart';

void expectGatePasses(StepResult result) {
  expect(result.exitCode, 0, reason: result.errors);
  expect(result.log, isEmpty);
  expect(result.writes, isEmpty);
}

/// Expects a failure whose only log line is an error starting with [message],
/// so a broken fake can't pass for a closed gate.
void expectGateFails(StepResult result, String message) {
  expect(result.exitCode, isNonZero);
  expect(LineSplitter.split(result.log), [startsWith('::error::$message')]);
  expect(result.writes, isEmpty);
}
