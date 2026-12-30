import 'package:flutter_test/flutter_test.dart';

import 'workflow_step.dart';

const _workflow = r'''
jobs:
  greet:
    env:
      TOKEN: ${{ github.token }}
      LIMIT: 3
      SHARED: job
    steps:
      - uses: actions/checkout@v6
      - name: Say hello
        env:
          SHARED: step
        run: echo hello
      - name: Say the title
        run: echo "${{ github.event.issue.title }}"
      - name: Use Python
        shell: python
        run: print("hello")
      - name: Check out
        uses: actions/checkout@v6
''';

WorkflowStep _read(String name, {String job = 'greet'}) =>
    WorkflowStep.parse(_workflow, job: job, name: name);

Matcher _failsNaming(String problem) => throwsA(
  isA<StateError>().having((e) => e.message, 'message', contains(problem)),
);

void main() {
  test('AC-2: a missing job fails, naming it', () {
    expect(
      () => _read('Say hello', job: 'missing'),
      _failsNaming('No job "missing"'),
    );
  });

  test('AC-2: a missing step fails, naming it and its job', () {
    expect(
      () => _read('Say bye'),
      _failsNaming('No step "Say bye" in job "greet"'),
    );
  });

  test('AC-2: an env expression with no context value fails, naming it', () {
    expect(
      () => _read('Say hello').environment({'PR': '12'}),
      _failsNaming('No context value for env "TOKEN"'),
    );
  });

  test('AC-2: an expression inside the script fails, naming the step', () {
    expect(
      () => _read('Say the title'),
      _failsNaming(r'The script of "Say the title" contains ${{'),
    );
  });

  test('a step with no script or an unsupported shell fails', () {
    expect(() => _read('Check out'), _failsNaming('has no run script'));
    expect(() => _read('Use Python'), _failsNaming('shell "python"'));
  });

  test('only a checkout before the step counts', () {
    final withoutCheckout = _workflow.replaceFirst(
      '      - uses: actions/checkout@v6\n',
      '',
    );

    expect(_read('Say hello').hasCheckout, isTrue);
    expect(
      WorkflowStep.parse(
        withoutCheckout,
        job: 'greet',
        name: 'Say hello',
      ).hasCheckout,
      isFalse,
    );
  });

  for (final (owner, workflow) in [
    ('The workflow', 'defaults: {}\n$_workflow'),
    (
      'Job "greet"',
      _workflow.replaceFirst('    env:', '    defaults: {}\n    env:'),
    ),
  ]) {
    test('$owner with defaults fails, because they can change the shell', () {
      expect(
        () => WorkflowStep.parse(workflow, job: 'greet', name: 'Say hello'),
        _failsNaming('$owner has unsupported "defaults"'),
      );
    });
  }

  test('literal env values come from the YAML, whatever the context says', () {
    final environment = _read('Say hello')
        .environment({'TOKEN': 'dummy', 'PR': '12', 'LIMIT': '99'});

    expect(environment, {
      'TOKEN': 'dummy',
      'PR': '12',
      'LIMIT': '3',
      'SHARED': 'step',
    });
  });
}
