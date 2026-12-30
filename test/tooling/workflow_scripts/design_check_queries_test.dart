import 'package:flutter_test/flutter_test.dart';

import 'design_check.dart';
import 'timeline_events.dart';

final _needsDesign = TimelineEvents.labeled('needs-design');
final _signedOff = TimelineEvents.labeled(
  'design-signed-off',
  by: TimelineEvents.owner,
);

void main() {
  test('AC-9: a sign-off on page 2 clears needs-design on page 1', () async {
    final result = await DesignCheck.run([_needsDesign], page2: [_signedOff]);

    DesignCheck.expectPasses(result);
  });

  test('AC-9: needs-design on page 2 undoes a sign-off on page 1', () async {
    final result = await DesignCheck.run([_signedOff], page2: [_needsDesign]);

    DesignCheck.expectSentBack(result);
  });

  test('AC-10: a failed timeline query fails the step', () async {
    const query = 'api ${DesignCheck.timelineRequest}';

    final result = await DesignCheck.run(
      [_needsDesign],
      failingCommands: {query},
    );

    expect(result.errors, contains('told to fail: $query'));
    expect(result.exitCode, isNonZero);
    expect(result.outputs, isEmpty);
    expect(result.writes, isEmpty);
  });

  test('AC-11: a new design run only removes earlier approvals', () async {
    final result = await DesignCheck.run([
      _needsDesign,
      _signedOff,
    ], queue: 'needs-design');

    expect(result.exitCode, 0);
    expect(result.outputs, isEmpty);
    expect(result.commands, [
      '${DesignCheck.editIssue} --remove-label design-signed-off,design-minor',
    ]);
  });
}
