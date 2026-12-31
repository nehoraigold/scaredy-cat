import 'package:flutter_test/flutter_test.dart';

import 'changed_files_step.dart';
import 'step_result.dart';

const _otherFiles = [
  'README.md',
  'lib/domain/movies/movie.dart',
  'docs/.github/a.md',
];
const _protectedFiles = ['.github/workflows/ci.yml', '.claude/agents/qa.md'];

void _expectPassed(
  StepResult result, {
  Map<String, String> outputs = const {},
}) {
  expect(result.exitCode, 0, reason: result.errors);
  expect(result.outputs, outputs);
}

void main() {
  for (final step in ChangedFilesStep.values) {
    test('${step.name} fails when GitHub fails to list the files', () async {
      final result = await step.run(null);

      expect(result.exitCode, isNot(0));
      expect(result.errors, contains('no response for: repos/owner/app/pulls'));
      expect(result.outputs, isEmpty);
    });
  }

  group('detectUiChanges', () {
    const step = ChangedFilesStep.detectUiChanges;

    for (final path in [
      'lib/ui/app_name.dart',
      'lib/screens/home.dart',
      'lib/components/card.dart',
      'test/ui/golden/goldens/movies_loaded.png',
    ]) {
      test('finds a UI change in $path', () async {
        final result = await step.run([
          [..._otherFiles, path],
        ]);

        _expectPassed(result, outputs: {'touches_ui': 'true'});
      });
    }

    test('finds a UI change on the second page of files', () async {
      final result = await step.run([
        _otherFiles,
        ['lib/ui/app_name.dart'],
      ]);

      _expectPassed(result, outputs: {'touches_ui': 'true'});
    });

    for (final (name, files) in [
      ('other files', _otherFiles),
      ('no files', <String>[]),
    ]) {
      test('finds no UI change in a PR with $name', () async {
        _expectPassed(
          await step.run([files]),
          outputs: {'touches_ui': 'false'},
        );
      });
    }
  });

  group('agentProtectedPaths', () {
    const step = ChangedFilesStep.agentProtectedPaths;

    for (final path in _protectedFiles) {
      test("blocks an agent's PR that changes $path", () async {
        final result = await step.run([
          _otherFiles,
          [path],
        ]);

        _expectPassed(result, outputs: {'blocked': 'true'});
        expect(result.log, contains('Skipping architect.'));
      });
    }

    test('lets the agent run on a PR with no protected files', () async {
      _expectPassed(await step.run([_otherFiles]));
    });

    test("lets a reviewer run on the owner's platform PR", () async {
      final result = await step.run(
        [_protectedFiles],
        author: ChangedFilesStep.owner,
        isPlatformPr: true,
      );

      _expectPassed(result);
    });

    for (final (name, author, isPlatformPr, role) in [
      ('the developer', ChangedFilesStep.owner, true, 'developer'),
      ('an unlabeled PR', ChangedFilesStep.owner, false, 'architect'),
      ("an agent's platform PR", ChangedFilesStep.agent, true, 'architect'),
    ]) {
      test('blocks $name when protected files change', () async {
        final result = await step.run(
          [_protectedFiles],
          author: author,
          isPlatformPr: isPlatformPr,
          role: role,
        );

        _expectPassed(result, outputs: {'blocked': 'true'});
      });
    }
  });

  group('ciProtectedPaths', () {
    const step = ChangedFilesStep.ciProtectedPaths;

    test("fails an agent's PR and names only its protected files", () async {
      final result = await step.run([_otherFiles, _protectedFiles]);

      expect(result.exitCode, 1);
      expect(result.log, endsWith(':\n${_protectedFiles.join('\n')}\n'));
    });

    test('passes a PR with no protected files', () async {
      _expectPassed(await step.run([_otherFiles]));
    });

    test("passes the owner's PR that changes protected files", () async {
      final result = await step.run([
        _protectedFiles,
      ], author: ChangedFilesStep.owner);

      _expectPassed(result);
    });
  });
}
