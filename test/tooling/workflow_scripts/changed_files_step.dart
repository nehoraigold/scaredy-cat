import 'step_result.dart';
import 'workflow_step.dart';
import 'workflow_step_runner.dart';

/// The guardrail steps that decide from the list of files PR 12 changes.
enum ChangedFilesStep {
  detectUiChanges('agent-review.yml', 'prepare', 'Detect UI changes'),
  agentProtectedPaths('agent.yml', 'run', 'Check protected paths'),
  ciProtectedPaths(
    'ci.yml',
    'protected-paths',
    'Only the platform engineer may change .github/ and .claude/',
  );

  const ChangedFilesStep(this._workflow, this._job, this._name);

  static const owner = 'owner';
  static const agent = 'claude[bot]';

  static const _repository = '$owner/app';
  static const _request = 'repos/$_repository/pulls/12/files?per_page=100';

  final String _workflow;
  final String _job;
  final String _name;

  /// Runs the step for a PR whose changed files GitHub lists in [pages], or
  /// fails to list when [pages] is null.
  Future<StepResult> run(
    List<List<String>>? pages, {
    String author = agent,
    bool isPlatformPr = false,
    String role = 'architect',
  }) => runWorkflowStep(
    WorkflowStep.read('.github/workflows/$_workflow', job: _job, name: _name),
    context: {
      'GH_TOKEN': 'dummy-token',
      'GITHUB_REPOSITORY': _repository,
      'PR': '12',
      'AUTHOR': author,
      'OWNER': owner,
      'IS_PLATFORM_PR': '$isPlatformPr',
      'ROLE': role,
    },
    responses: {if (pages != null) _request: pages.map(_filesJson).toList()},
  );

  static List<Object?> _filesJson(List<String> paths) => [
    for (final path in paths) {'filename': path},
  ];
}
