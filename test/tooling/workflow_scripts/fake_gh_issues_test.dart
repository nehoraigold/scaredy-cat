import 'package:flutter_test/flutter_test.dart';

import 'inline_script.dart';
import 'queue_samples.dart';
import 'step_result.dart';

const _issue = QueueSamples.issue;
const _pullRequest = QueueSamples.pullRequest;
const _numbers = "--json number --jq '.[].number'";

final _responses = {
  'issue list': [
    [
      _issue(1, labels: ['bug']),
      _issue(2, labels: ['bug', 'P1']),
      _issue(3, labels: ['bug', 'P1', 'blocked']),
      _issue(4, labels: ['bug'], state: 'CLOSED'),
    ],
  ],
  'pr list': [
    [
      _pullRequest(5),
      _pullRequest(6, author: 'the-owner'),
      _pullRequest(7, state: 'MERGED'),
    ],
  ],
  'issue view 2': [_issue(2, body: 'Why')],
  'pr view 5': [_pullRequest(5)],
};

Future<StepResult> _run(String command, {bool hasCheckout = true}) =>
    runInlineScript(command, responses: _responses, hasCheckout: hasCheckout);

void main() {
  for (final (options, listed) in [
    ('issue list', '3\n2\n1\n'),
    ('issue list --state all', '4\n3\n2\n1\n'),
    ('issue list --state closed', '4\n'),
    ('issue list --label bug --label P1', '3\n2\n'),
    ('issue list --search "-label:P1 -label:blocked"', '1\n'),
    ('issue list --limit 1', '3\n'),
    ('pr list', '6\n5\n'),
    ('pr list --state all --author app/claude', '7\n5\n'),
  ]) {
    test('gh $options lists only the matches, newest first', () async {
      final result = await _run('gh $options $_numbers');

      expect(result.log, listed);
    });
  }

  test('gh lists 30 items unless --limit says otherwise', () async {
    final result = await runInlineScript(
      'gh pr list --json number --jq length',
      responses: {
        'pr list': [QueueSamples.openAgentPrs(31)],
      },
      hasCheckout: true,
    );

    expect(result.log, '30\n');
  });

  for (final command in ['issue view 2', 'pr view 5']) {
    test('gh $command shows --jq only the fields named in --json', () async {
      final known = await _run('gh $command --json state --jq .');
      final unknown = await _run('gh $command --json size --jq .');

      expect(known.log, '{"state":"OPEN"}\n');
      expect(unknown.exitCode, 1);
      expect(unknown.errors, contains('no field: size'));
    });
  }

  for (final (options, problem) in [
    ('issue view 404 --json state', 'no response for: issue view 404'),
    ('pr view 404 --json state', 'no response for: pr view 404'),
    ('issue list --author me --json number', 'unknown option: --author'),
    ('issue list --state new --json number', 'unknown state: new'),
    (
      'issue list --search label:bug --json number',
      'unknown search term: label:bug',
    ),
  ]) {
    test('gh $options exits 1 and says why', () async {
      final result = await _run('gh $options');

      expect(result.exitCode, 1);
      expect(result.errors, contains(problem));
    });
  }

  for (final command in ['issue list', 'issue view 2', 'pr view 5']) {
    test('gh $command needs --repo only without a checkout', () async {
      final withRepo = await _run(
        'gh $command --repo o/r --json number',
        hasCheckout: false,
      );
      final without = await _run(
        'gh $command --json number',
        hasCheckout: false,
      );

      expect(withRepo.exitCode, 0);
      expect(without.exitCode, 1);
      expect(
        without.errors,
        contains('no --repo: ${command.split(' ').take(2).join(' ')}'),
      );
    });
  }
}
