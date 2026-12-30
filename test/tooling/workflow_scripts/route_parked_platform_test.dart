import 'package:flutter_test/flutter_test.dart';

import 'route_parked_run.dart';
import 'wip_samples.dart';

const _stage = 'needs-tech-plan';

final _platformIssue = WipSamples.parked(
  5,
  stage: _stage,
  labels: ['platform'],
);

void main() {
  test('AC-6: a platform issue goes in although every cap is full', () async {
    final result = await runRouteParked([
      _platformIssue,
      ...WipSamples.claimed(5),
      ...WipSamples.allPlanning(3),
    ], eventIssue: 5);

    expectRoutes(result, {5: _stage});
  });

  test('AC-6: a platform issue takes no place from the next one', () async {
    final result = await runRouteParked([
      ...WipSamples.planning(_stage, 2),
      _platformIssue,
      WipSamples.parked(6, stage: _stage),
    ]);

    expectRoutes(result, {5: _stage, 6: _stage});
  });
}
