import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

import 'agent_review_steps.dart';
import 'agent_run_steps.dart';
import 'workflow_yaml.dart';

final _review = WorkflowYaml.read(AgentReviewSteps.workflowPath);
final _agent = WorkflowYaml.read(AgentRunSteps.workflowPath);

final _gate = _review.jobs[AgentReviewSteps.gateJob]!;
final _gateSteps = _review.stepsOf(AgentReviewSteps.gateJob);

YamlMap _triggers(WorkflowYaml workflow) => workflow.root['on'] as YamlMap;

YamlMap _stepWithId(WorkflowYaml workflow, String job, String id) =>
    workflow.stepsOf(job).singleWhere((step) => step['id'] == id);

void main() {
  test('#418 AC-1: the tests run the scripts the workflow has', () {
    expect(
      [
        AgentReviewSteps.requireStarted().script,
        AgentReviewSteps.requireApprovals().script,
      ],
      [for (final step in _gateSteps) step['run']],
    );
  });

  test('#418 AC-17: the gate runs whatever happened to the reviewers', () {
    expect(
      _gate['if'],
      r"${{ always() && needs.prepare.result != 'skipped' }}",
    );
    expect(_gate['needs'], ['prepare', 'qa', 'architecture', 'design']);
    expect(_gate.keys, isNot(contains('continue-on-error')));
  });

  test("#418 AC-18: the gate reads each reviewer's own job and the PR's "
      'author', () {
    expect(_gate['env'], {
      'GH_TOKEN': r'${{ github.token }}',
      'PR': r'${{ github.event.pull_request.number }}',
      'BY_OWNER': r'${{ github.event.pull_request.user.login == github.repository_owner }}',
      'TOUCHES_UI': r'${{ needs.prepare.outputs.touches_ui }}',
      'QA_STARTED': r'${{ needs.qa.outputs.started }}',
      'ARCHITECTURE_STARTED': r'${{ needs.architecture.outputs.started }}',
      'DESIGN_STARTED': r'${{ needs.design.outputs.started }}',
    });
  });

  test("#418 AC-19: only the approval check skips the owner's PRs", () {
    expect(_gateSteps, hasLength(2));
    final [started, approvals] = _gateSteps;

    expect(started['name'], AgentReviewSteps.requireStartedName);
    expect(started.keys, unorderedEquals(['name', 'run']));
    expect(approvals['name'], AgentReviewSteps.requireApprovalsName);
    expect(approvals.keys, unorderedEquals(['name', 'if', 'run']));
    expect(approvals['if'], "env.BY_OWNER != 'true'");
  });

  test('#418 AC-20: only drafts and no-agent-review skip the gate, and '
      'touches_ui comes from the UI check', () {
    final prepare = _review.jobs['prepare']!;

    expect(
      prepare['if'],
      r'${{ !github.event.pull_request.draft && '
      "!contains(github.event.pull_request.labels.*.name, 'no-agent-review') }}",
    );
    expect(prepare['outputs'], {
      'touches_ui': r'${{ steps.scope.outputs.touches_ui }}',
    });
    expect(
      _stepWithId(_review, 'prepare', 'scope')['name'],
      'Detect UI changes',
    );
  });

  test('#418 AC-21: the gate runs again on every change that needs it', () {
    expect(
      (_triggers(_review)['pull_request'] as YamlMap)['types'],
      unorderedEquals([
        'opened',
        'synchronize',
        'reopened',
        'ready_for_review',
      ]),
    );
  });

  test('#418 AC-22: a reviewer counts as started only if the protected-path '
      "check didn't block it", () {
    const job = AgentRunSteps.job;
    final outputs =
        (_triggers(_agent)['workflow_call'] as YamlMap)['outputs'] as YamlMap;
    final gate = _stepWithId(_agent, job, 'gate');

    expect(
      (outputs['started'] as YamlMap)['value'],
      r'${{ jobs.run.outputs.started }}',
    );
    expect(
      (_agent.jobs[job]!['outputs'] as YamlMap)['started'],
      r'${{ steps.gate.outputs.go }}',
    );
    expect(gate.keys, unorderedEquals(['name', 'id', 'run']));
    expect(
      gate['run'],
      r'''echo "go=${{ steps.protected.outputs.blocked != 'true' }}" >> "$GITHUB_OUTPUT"''',
    );
    expect(
      _stepWithId(_agent, job, 'protected')['name'],
      'Check protected paths',
    );
  });
}
