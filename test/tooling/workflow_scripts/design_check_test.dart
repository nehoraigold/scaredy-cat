import 'package:flutter_test/flutter_test.dart';

import 'design_check.dart';
import 'timeline_events.dart';

const _designSignedOff = 'design-signed-off';
const _designMinor = 'design-minor';

final _needsDesign = TimelineEvents.labeled('needs-design');
final _signedOff = _signedOffBy(TimelineEvents.owner);
final _minor = TimelineEvents.labeled(_designMinor);

Map<String, Object?> _signedOffBy(String actor) =>
    TimelineEvents.labeled(_designSignedOff, by: actor);

void main() {
  for (final (name, timeline) in [
    ('an empty timeline', const <Object?>[]),
    (
      'a timeline of comments and other labels',
      [
        TimelineEvents.commented('needs-design'),
        TimelineEvents.labeled('needs-tech-plan'),
        TimelineEvents.unlabeled('needs-triage'),
      ],
    ),
  ]) {
    test('AC-1: $name passes', () async {
      DesignCheck.expectPasses(await DesignCheck.run(timeline));
    });
  }

  for (final queue in ['needs-tech-plan', 'needs-test-plan', 'ready-for-dev']) {
    test('AC-2: an unapproved design in $queue is sent back', () async {
      final result = await DesignCheck.run([_needsDesign], queue: queue);

      DesignCheck.expectSentBack(result, queue: queue);
    });
  }

  for (final actor in [TimelineEvents.owner, TimelineEvents.automation]) {
    test('AC-3: a design signed off by $actor passes', () async {
      final result = await DesignCheck.run([_needsDesign, _signedOffBy(actor)]);

      DesignCheck.expectPasses(result);
    });
  }

  for (final actor in [
    TimelineEvents.agent,
    'nehoraigold-agent',
    'an-outsider',
  ]) {
    test('AC-4: a design signed off by $actor is sent back', () async {
      final result = await DesignCheck.run([_needsDesign, _signedOffBy(actor)]);

      DesignCheck.expectSentBack(result);
    });
  }

  for (final remover in [
    TimelineEvents.owner,
    TimelineEvents.automation,
    TimelineEvents.agent,
  ]) {
    test('AC-5: a sign-off removed by $remover is sent back', () async {
      final result = await DesignCheck.run([
        _needsDesign,
        _signedOff,
        TimelineEvents.unlabeled(_designSignedOff, by: remover),
      ]);

      DesignCheck.expectSentBack(result);
    });
  }

  test('AC-6: a minor design passes', () async {
    DesignCheck.expectPasses(await DesignCheck.run([_needsDesign, _minor]));
  });

  test('AC-6: a design no longer marked minor is sent back', () async {
    final result = await DesignCheck.run([
      _needsDesign,
      _minor,
      TimelineEvents.unlabeled(_designMinor),
    ]);

    DesignCheck.expectSentBack(result);
  });

  for (final (label, approval) in [
    (_designSignedOff, _signedOff),
    (_designMinor, _minor),
  ]) {
    final redesigned = [_needsDesign, approval, _needsDesign];

    test('AC-7: needs-design makes an earlier $label stale', () async {
      DesignCheck.expectSentBack(await DesignCheck.run(redesigned));
    });

    test('AC-7: a new $label after the redesign passes', () async {
      final result = await DesignCheck.run([...redesigned, approval]);

      DesignCheck.expectPasses(result);
    });
  }

  group('AC-8: unrelated events', () {
    final unrelatedLabels = [
      TimelineEvents.labeled('needs-tech-plan'),
      TimelineEvents.unlabeled('needs-human'),
      TimelineEvents.unlabeled('needs-design'),
    ];

    for (final (label, approval) in [
      (_designSignedOff, _signedOff),
      (_designMinor, _minor),
    ]) {
      test("don't undo $label", () async {
        final result = await DesignCheck.run([
          _needsDesign,
          approval,
          ...unrelatedLabels,
          TimelineEvents.commented('needs-design'),
        ]);

        DesignCheck.expectPasses(result);
      });
    }

    test("don't approve a design", () async {
      final result = await DesignCheck.run([
        _needsDesign,
        ...unrelatedLabels,
        TimelineEvents.commented('Approved'),
      ]);

      DesignCheck.expectSentBack(result);
    });
  });
}
