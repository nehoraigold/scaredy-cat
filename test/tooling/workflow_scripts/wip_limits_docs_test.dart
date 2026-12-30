import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../text_expectations.dart';
import 'agent_pipeline_steps.dart';

String _role(String name) =>
    File('.claude/agents/$name.md').readAsStringSync();

/// The bullets under "Limits" in the workflow doc, by their bold name.
Map<String, String> _limits() {
  final section = File('docs/WORKFLOW.md')
      .readAsLinesSync()
      .skipWhile((line) => line != '## Limits')
      .skip(1)
      .takeWhile((line) => !line.startsWith('## '));
  final bullet = RegExp(r'^- \*\*(.+?):\*\* (.+)$');
  return {
    for (final match in section.map(bullet.firstMatch).nonNulls)
      match.group(1)!: match.group(2)!,
  };
}

void main() {
  test("AC-1: the caps in the doc are the job's", () {
    final caps = AgentPipelineSteps.routeParkedIssues().environment({
      'GH_TOKEN': 'dummy-token',
      'EVENT_ISSUE': '',
    });
    final limits = _limits();

    expect(
      limits['Developer cap'],
      startsWith('at most ${caps['DEVELOPER_CAP']} '),
    );
    expect(
      limits['Planning caps'],
      startsWith('at most ${caps['PLANNING_CAP']} issues each'),
    );
    expect(
      limits['Pull'],
      startsWith('when fewer than ${caps['READY_MINIMUM']} '),
    );
  });

  test('AC-1: the doc says what counts, what is exempt and what goes in '
      'first', () {
    final limits = _limits();

    expect(limits['Open PRs'], startsWith('at most 3 agent PRs'));
    expectAll(limits['What counts']!, [
      'only actionable issues',
      '`needs-human`',
      '`blocked`',
      'no open `Depends on:`',
      'Platform work (`needs-platform` or `platform`) never counts',
    ]);
    expect(limits['Pull'], contains('highest priority first, then oldest'));
    expect(limits, isNot(contains('Ready queue')));
  });

  test("AC-2: the PM and the coordinator point to the doc's limits", () {
    for (final role in ['product-manager', 'coordinator']) {
      expect(_role(role), contains('"Limits" in `docs/WORKFLOW.md`'));
      expectNone(_role(role), [
        'headed to `ready-for-dev`',
        'over its WIP limit',
        'ready-queue limit',
      ]);
    }
    expect(_role('coordinator'), contains('`WIP:` line'));
  });

  test('AC-2: every role that files issues parks new P2 and P3 ones', () {
    for (final role in ['product-manager', 'architect', 'qa-engineer']) {
      expect(_role(role), contains('`parked:'), reason: role);
    }
  });

  test('AC-2: the testing doc lists the routing script', () {
    expect(
      File('docs/TESTING.md').readAsStringSync(),
      contains('.github/scripts/route-parked-issues.sh'),
    );
  });
}
