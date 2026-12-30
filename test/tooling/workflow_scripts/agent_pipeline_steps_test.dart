import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'agent_pipeline_steps.dart';

const _plainShell = ['bash', '-e'];
const _pipefailShell = ['bash', '--noprofile', '--norc', '-eo', 'pipefail'];

/// [script] as it's indented under `run: |` in the workflow file.
String _indented(String script) => script
    .trimRight()
    .split('\n')
    .map((line) => line.isEmpty ? line : '          $line')
    .join('\n');

void main() {
  for (final (name, read, shell, limits) in [
    (
      'owner review label',
      AgentPipelineSteps.labelOwnerReview,
      _plainShell,
      {'MAX_ROUNDS': '3'},
    ),
    (
      'round count',
      AgentPipelineSteps.countRounds,
      _pipefailShell,
      {'MAX_ROUNDS': '3'},
    ),
    (
      'retry',
      AgentPipelineSteps.retryFailedRuns,
      _pipefailShell,
      {'MAX_RETRIES': '3', 'LOOKBACK_DAYS': '7'},
    ),
  ]) {
    test('AC-1: the $name script, shell and limits are the YAML ones', () {
      final step = read();
      final workflow = File(AgentPipelineSteps.workflowPath).readAsStringSync();
      final context = AgentPipelineSteps.context(event: 'schedule');

      expect(workflow, contains('run: |\n${_indented(step.script)}\n'));
      expect(step.shell, shell);
      expect(step.environment(context), {...context, ...limits});
    });
  }
}
