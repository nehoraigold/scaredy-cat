import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

import '../text_expectations.dart';
import 'agent_pipeline_steps.dart';

YamlMap _job() {
  final workflow = loadYaml(
    File(AgentPipelineSteps.workflowPath).readAsStringSync(),
  );
  return ((workflow as YamlMap)['jobs'] as YamlMap)['route-parked'] as YamlMap;
}

void main() {
  test('AC-30: the routing step has the agreed caps', () {
    final step = AgentPipelineSteps.routeParkedIssues();
    final context = {'GH_TOKEN': 'dummy-token', 'EVENT_ISSUE': '5'};

    expect(step.environment(context), {
      ...context,
      'DEVELOPER_CAP': '5',
      'PLANNING_CAP': '3',
      'READY_MINIMUM': '2',
    });
  });

  test('AC-30: runs take turns, and none is dropped', () {
    expect(_job()['concurrency'], {
      'group': 'agent-route-parked',
      'queue': 'max',
    });
  });

  test('AC-30: a parked label and both sweeps start the job, and no PR event '
      'does', () {
    final condition = _job()['if'] as String;

    expectAll(condition, [
      "github.event_name == 'issues' && "
          "startsWith(github.event.label.name, 'parked:')",
      '["schedule","workflow_dispatch"]',
    ]);
    expectNone(condition, ['pull_request']);
  });

  test('AC-30: the pipeline runs again only if an issue was routed', () {
    final steps = (_job()['steps'] as YamlList).cast<YamlMap>();
    YamlMap named(String name) =>
        steps.singleWhere((step) => step['name'] == name);
    final restart = named('Run the pipeline');

    expect(named('Route parked issues')['id'], 'route');
    expect(restart['if'], "steps.route.outputs.routed == 'true'");
    expect(restart['run'], contains('gh workflow run agent-pipeline.yml'));
  });
}
