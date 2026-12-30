import 'agent_pipeline_steps.dart';

/// Workflow runs and open PRs, with only the fields the retry sweep reads.
///
/// By default a run is a failed first attempt on the default PR's latest commit.
abstract final class AgentRunSamples {
  static const olderCommit = 'older-commit';
  static const _latestCommit = 'latest-commit';

  static Map<String, Object?> run(
    int id, {
    int pr = 12,
    String? conclusion = 'failure',
    int attempt = 1,
    String commit = _latestCommit,
    String headRepository = AgentPipelineSteps.repository,
  }) => {
    'id': id,
    'conclusion': conclusion,
    'run_attempt': attempt,
    'head_branch': _branchOf(pr),
    'head_sha': commit,
    'display_title': 'Fix the timer',
    'repository': {'full_name': AgentPipelineSteps.repository},
    'head_repository': {'full_name': headRepository},
  };

  /// A run that fixes conflicts. It runs on `main` and names its PR only in
  /// [title].
  static Map<String, Object?> conflictRun(
    int id, {
    String title = 'Agent fix conflicts: PR #12',
  }) => {
    ...run(id, commit: 'main-commit'),
    'head_branch': 'main',
    'display_title': title,
  };

  static Map<String, Object?> openPr({
    int number = 12,
    List<String> labels = const [],
    String mergeable = 'MERGEABLE',
    bool isFromFork = false,
  }) => {
    'number': number,
    'state': 'OPEN',
    'headRefName': _branchOf(number),
    'headRefOid': _latestCommit,
    'isCrossRepository': isFromFork,
    'labels': [
      for (final label in labels) {'name': label},
    ],
    'mergeable': mergeable,
  };

  static String _branchOf(int pr) => 'claude/$pr-fix';
}
