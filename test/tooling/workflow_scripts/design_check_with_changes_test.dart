import 'package:flutter_test/flutter_test.dart';

import 'design_check.dart';
import 'timeline_events.dart';

const _withChanges = 'design-signed-off-with-changes';

final _needsDesign = TimelineEvents.labeled('needs-design');
final _signedOffWithChanges = TimelineEvents.labeled(
  _withChanges,
  by: TimelineEvents.automation,
);

void main() {
  for (final actor in [TimelineEvents.owner, TimelineEvents.automation]) {
    test('a design signed off with changes by $actor passes', () async {
      final result = await DesignCheck.run([
        _needsDesign,
        TimelineEvents.labeled(_withChanges, by: actor),
        TimelineEvents.unlabeled('needs-design'),
      ]);

      DesignCheck.expectPasses(result);
    });
  }

  test('a design signed off with changes by an agent is sent back', () async {
    final result = await DesignCheck.run([
      _needsDesign,
      TimelineEvents.labeled(_withChanges),
    ]);

    DesignCheck.expectSentBack(result);
  });

  for (final remover in [TimelineEvents.automation, TimelineEvents.agent]) {
    test('a sign-off with changes removed by $remover is sent back', () async {
      final result = await DesignCheck.run([
        _needsDesign,
        _signedOffWithChanges,
        TimelineEvents.unlabeled(_withChanges, by: remover),
      ]);

      DesignCheck.expectSentBack(result);
    });
  }

  test('needs-design after a sign-off with changes is sent back', () async {
    final result = await DesignCheck.run([
      _needsDesign,
      _signedOffWithChanges,
      _needsDesign,
    ]);

    DesignCheck.expectSentBack(result);
  });
}
