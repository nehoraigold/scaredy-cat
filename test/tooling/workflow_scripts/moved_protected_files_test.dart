import 'package:flutter_test/flutter_test.dart';

import 'changed_files_step.dart';
import 'step_result.dart';

const _newPath = 'docs/moved.md';

Future<StepResult> _runWithMoveFrom(ChangedFilesStep step, String oldPath) =>
    step.run(
      [
        ['README.md', _newPath],
      ],
      previousPaths: {_newPath: oldPath},
    );

void main() {
  for (final oldPath in [
    '.github/scripts/claim-next-issue.sh',
    '.claude/agents/designer.md',
  ]) {
    test("agentProtectedPaths blocks an agent's PR that moves $oldPath out of "
        'its protected folder', () async {
      final result = await _runWithMoveFrom(
        ChangedFilesStep.agentProtectedPaths,
        oldPath,
      );

      expect(result.exitCode, 0, reason: result.errors);
      expect(result.outputs, {'blocked': 'true'});
    });

    test("ciProtectedPaths fails an agent's PR that moves $oldPath out of its "
        'protected folder, and names the old path', () async {
      final result = await _runWithMoveFrom(
        ChangedFilesStep.ciProtectedPaths,
        oldPath,
      );

      expect(result.exitCode, 1);
      expect(result.log, endsWith(':\n$oldPath\n'));
    });
  }

  for (final step in [
    ChangedFilesStep.agentProtectedPaths,
    ChangedFilesStep.ciProtectedPaths,
  ]) {
    test('${step.name} passes a PR that moves an unprotected file', () async {
      final result = await _runWithMoveFrom(step, 'docs/old.md');

      expect(result.exitCode, 0, reason: result.errors);
      expect(result.outputs, isEmpty);
    });
  }
}
