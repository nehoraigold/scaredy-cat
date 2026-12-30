import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

import 'agent_review_steps.dart';
import 'agent_run_steps.dart';
import 'reviewer.dart';
import 'workflow_step.dart';
import 'workflow_yaml.dart';

const _agentAction = 'anthropics/claude-code-action@';
const _input = 'approval_label';

final _agent = WorkflowYaml.read(AgentRunSteps.workflowPath);
final _steps = _agent.stepsOf(AgentRunSteps.job);

YamlMap _verdictStep() => _steps.singleWhere(
  (step) => step['name'] == AgentRunSteps.requireVerdictName,
);

YamlMap _agentStep() =>
    _steps.singleWhere((step) => '${step['uses']}'.startsWith(_agentAction));

/// The `with:` values of every review job that runs an agent.
Iterable<YamlMap> _reviewInputs() =>
    WorkflowYaml.read(AgentReviewSteps.workflowPath).jobs.values
        .where((job) => job['uses'] == './${AgentRunSteps.workflowPath}')
        .map((job) => job['with'] as YamlMap);

List<String> _resetLabels() {
  final step = WorkflowStep.read(
    AgentReviewSteps.workflowPath,
    job: 'prepare',
    name: 'Reset approvals',
  );
  final option = RegExp('--remove-label "([^"]+)"').firstMatch(step.script)!;
  return option.group(1)!.split(',');
}

void main() {
  test('#416 AC-14: the check runs only after a review session finished', () {
    expect(
      _verdictStep()['if'],
      "inputs.approval_label != '' && steps.agent.outputs.conclusion != ''",
    );
    expect(_agentStep()['id'], 'agent');
    expect(
      _steps.indexOf(_agentStep()),
      lessThan(_steps.indexOf(_verdictStep())),
    );
  });

  test('#416 AC-14: nothing hides a failed session or check', () {
    final job = _agent.jobs[AgentRunSteps.job]!;

    for (final owner in [job, _agentStep(), _verdictStep()]) {
      expect(owner.keys, isNot(contains('continue-on-error')));
    }
  });

  test("#416 AC-15: the check gets the run's own PR, role and label", () {
    expect(_verdictStep()['env'], {
      'GH_TOKEN': r'${{ github.token }}',
      'PR': r'${{ github.event.pull_request.number }}',
      'ROLE': r'${{ inputs.role }}',
      'APPROVAL_LABEL': r'${{ inputs.approval_label }}',
    });
  });

  test('#416 AC-16: the check is off unless a caller passes a label', () {
    final triggers = _agent.root['on'] as YamlMap;
    final inputs = (triggers['workflow_call'] as YamlMap)['inputs'] as YamlMap;
    final input = inputs[_input] as YamlMap;

    expect(input['type'], 'string');
    expect(input['default'], '');
    expect(input['required'], isNot(true));
  });

  test('#416 AC-17: each review job passes the label its reviewer adds', () {
    final passed = [
      for (final inputs in _reviewInputs()) (inputs['role'], inputs[_input]),
    ];

    expect(
      passed,
      unorderedEquals([
        for (final reviewer in Reviewer.values)
          (reviewer.role, reviewer.approvalLabel),
      ]),
    );
  });

  test('#416 AC-17: a new commit resets the label of every reviewer', () {
    expect(
      _resetLabels(),
      unorderedEquals([
        for (final reviewer in Reviewer.values) reviewer.approvalLabel,
      ]),
    );
  });

  test('#416 AC-18: no other workflow passes a label', () {
    const reviewWorkflows = {
      AgentRunSteps.workflowPath,
      AgentReviewSteps.workflowPath,
    };
    final others = Directory('.github/workflows')
        .listSync()
        .whereType<File>()
        .where((file) => !reviewWorkflows.contains(file.path));

    expect(others, isNotEmpty);
    expect(
      others.where((file) => file.readAsStringSync().contains(_input)),
      isEmpty,
    );
  });
}
