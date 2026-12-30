import 'package:flutter_test/flutter_test.dart';

import 'queue_samples.dart';
import 'route_parked_run.dart';
import 'wip_samples.dart';

const _issue = QueueSamples.issue;
const _countedLabels = [
  WipSamples.development,
  'in-progress',
  ...WipSamples.planningStages,
];

void main() {
  for (final label in _countedLabels) {
    for (final (name, labels, body) in [
      ('is labeled needs-human', ['needs-human'], ''),
      ('is labeled blocked', ['blocked'], ''),
      ('waits on an open issue', <String>[], 'Depends on: #1'),
      ('waits on an open PR', <String>[], 'Depends on: #100'),
    ]) {
      test("AC-3: an issue in $label that $name isn't counted", () async {
        final result = await runRouteParked(
          [
            WipSamples.blocker,
            _issue(5, labels: [label, ...labels], body: body),
          ],
          pullRequests: [QueueSamples.pullRequest(100, author: 'the-owner')],
        );

        expectCounts(result, wipLine());
      });
    }
  }

  for (final (name, body, waiting) in [
    ('closed dependencies counts', 'Depends on: #2, #3', 1),
    ('a mid-sentence mention counts', 'This one depends on: #1', 1),
    ("an indented, lowercase line doesn't", 'Why.\n  depends on: #1', 0),
    ("a second line doesn't", 'Depends on: #3\nDepends on: #1', 0),
    ("one open dependency of two doesn't", 'Depends on: #3, #1', 0),
    ("CRLF line endings doesn't", 'Why.\r\nDepends on: #1\r\n', 0),
  ]) {
    test('AC-4: of the issues that name others, one with $name', () async {
      final result = await runRouteParked([
        WipSamples.blocker,
        _issue(5, labels: [WipSamples.development], body: body),
      ]);

      expectCounts(result, wipLine(developer: waiting, waiting: waiting));
    });
  }

  for (final platform in ['platform', 'needs-platform']) {
    test("AC-6: $platform issues aren't counted in any stage", () async {
      final result = await runRouteParked([
        for (final (index, label) in _countedLabels.indexed)
          _issue(5 + index, labels: [label, platform]),
      ]);

      expectCounts(result, wipLine());
    });
  }
}
