import 'package:flutter_test/flutter_test.dart';

import 'claim_path.dart';
import 'claim_run.dart';
import 'queue_samples.dart';

const _issue = QueueSamples.issue;
const _ready = QueueSamples.ready;

void main() {
  for (final path in ClaimPath.values) {
    group('On the ${path.name} path,', () {
      test('AC-2: a closed issue is not claimed', () async {
        final result = await path.run([_ready(5, state: 'CLOSED')]);

        expectClaimsNothing(result);
      });

      for (final label in ['in-progress', 'needs-human', 'blocked']) {
        test('AC-3: an issue labeled $label is not claimed', () async {
          final result = await path.run([
            _ready(5, labels: [label]),
          ]);

          expectClaimsNothing(result);
        });
      }

      test('AC-4: an issue with an open dependency is not claimed', () async {
        final result = await path.run([
          _ready(5, body: 'Depends on: #3'),
          _issue(3),
        ]);

        expectClaimsNothing(result);
        expect(result.errors, 'Issue #5 waits on #3.\n');
      });

      for (final (name, body) in [
        ('second of two dependencies', 'Depends on: #3, #4'),
        ('indented, lowercase dependency', 'Why.\n  depends on: #4'),
        ('dependency on a second line', 'Depends on: #3\nDepends on: #4'),
        ('dependency with CRLF line endings', 'Why.\r\nDepends on: #4\r\n'),
      ]) {
        test('AC-5: an open $name holds the issue back', () async {
          final result = await path.run([
            _ready(5, body: body),
            _issue(3, state: 'CLOSED'),
            _issue(4),
          ]);

          expectClaimsNothing(result);
          expect(result.errors, 'Issue #5 waits on #4.\n');
        });
      }

      for (final (name, body) in [
        ('only closed or merged dependencies', 'Depends on: #3, #4'),
        ('a mention of an open issue', 'Fixes the timer, see #6'),
        ('"depends on" mid-sentence', 'This one depends on: #6'),
        ('an empty body', ''),
      ]) {
        test('AC-5: an issue with $name is claimed', () async {
          final result = await path.run([
            _ready(5, body: body),
            _issue(3, state: 'CLOSED'),
            _issue(4, state: 'MERGED'),
            _issue(6),
          ]);

          expectClaims(result, 5);
        });
      }
    });
  }
}
