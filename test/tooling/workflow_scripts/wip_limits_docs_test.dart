import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

import 'agent_pipeline_steps.dart';
import 'workflow_yaml.dart';

String _role(String name) => File('.claude/agents/$name.md').readAsStringSync();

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

/// A bullet's first number is its cap, however the bullet is worded.
String? _firstNumber(String? bullet) =>
    RegExp(r'\b\d+\b').firstMatch(bullet ?? '')?.group(0);

String _openPrCap() {
  final workflow = WorkflowYaml.read(AgentPipelineSteps.workflowPath);
  return (workflow.jobs['develop']!['with'] as YamlMap)['wip_limit'] as String;
}

void main() {
  test("AC-1: the caps in the doc are the pipeline's", () {
    final caps = AgentPipelineSteps.routeParkedIssues().environment({
      'GH_TOKEN': 'dummy-token',
      'EVENT_ISSUE': '',
    });
    final limits = _limits();

    expect(_firstNumber(limits['Open PRs']), _openPrCap());
    expect(_firstNumber(limits['Developer cap']), caps['DEVELOPER_CAP']!);
    expect(_firstNumber(limits['Planning caps']), caps['PLANNING_CAP']!);
    expect(_firstNumber(limits['Pull']), caps['READY_MINIMUM']!);
  });

  test('AC-2: the coordinator reads the counts from the WIP: log line', () {
    expect(_role('coordinator'), contains('`WIP:`'));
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
