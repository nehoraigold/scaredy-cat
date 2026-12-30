import 'dart:io';

import 'package:yaml/yaml.dart';

/// One `run:` step, exactly as the workflow file has it.
final class WorkflowStep {
  WorkflowStep._({
    required this.script,
    required this.shell,
    required this.hasCheckout,
    required this._env,
  });

  factory WorkflowStep.read(
    String workflowPath, {
    required String job,
    required String name,
  }) => WorkflowStep.parse(
    File(workflowPath).readAsStringSync(),
    job: job,
    name: name,
  );

  /// Throws a [StateError] naming what's missing, so a renamed job or step
  /// can't leave a test running nothing.
  factory WorkflowStep.parse(
    String workflow, {
    required String job,
    required String name,
  }) {
    final root = loadYaml(workflow) as YamlMap;
    final jobMap = (root['jobs'] as YamlMap)[job] as YamlMap?;
    if (jobMap == null) throw StateError('No job "$job"');
    _rejectDefaults(root, 'The workflow');
    _rejectDefaults(jobMap, 'Job "$job"');
    final step = _stepNamed(name, jobMap, job);
    return WorkflowStep._(
      script: _scriptOf(step, name),
      shell: _shellCommand(step['shell'] as String?),
      hasCheckout: _hasCheckoutBefore(step, jobMap),
      env: {..._envOf(jobMap), ..._envOf(step)},
    );
  }

  static const _expressionStart = r'${{';
  static const _checkoutAction = 'actions/checkout@';

  final String script;

  /// The command that runs the script file, as Actions builds it.
  final List<String> shell;

  /// Whether the job checks the repository out before this step.
  final bool hasCheckout;

  final Map<String, String> _env;

  /// The job's and the step's literal `env:` values, plus [context] for the
  /// `${{ }}` ones. A literal wins over [context], so a test can't override it.
  Map<String, String> environment(Map<String, String> context) {
    final literals = {..._env}
      ..removeWhere((_, value) => value.contains(_expressionStart));
    for (final name in _env.keys) {
      if (!literals.containsKey(name) && !context.containsKey(name)) {
        throw StateError('No context value for env "$name": ${_env[name]}');
      }
    }
    return {...context, ...literals};
  }

  /// `defaults:` can change a step's shell, which [shell] would miss.
  static void _rejectDefaults(YamlMap owner, String ownerName) {
    if (owner.containsKey('defaults')) {
      throw StateError('$ownerName has unsupported "defaults"');
    }
  }

  static YamlMap _stepNamed(String name, YamlMap job, String jobName) =>
      (job['steps'] as YamlList).cast<YamlMap>().firstWhere(
        (step) => step['name'] == name,
        orElse: () => throw StateError('No step "$name" in job "$jobName"'),
      );

  static bool _hasCheckoutBefore(YamlMap step, YamlMap job) =>
      (job['steps'] as YamlList)
          .cast<YamlMap>()
          .takeWhile((earlier) => !identical(earlier, step))
          .any((earlier) => '${earlier['uses']}'.startsWith(_checkoutAction));

  static String _scriptOf(YamlMap step, String name) {
    final script = step['run'] as String?;
    if (script == null) throw StateError('Step "$name" has no run script');
    if (script.contains(_expressionStart)) {
      throw StateError(
        'The script of "$name" contains $_expressionStart, which only Actions '
        'can evaluate. Pass the value through env instead.',
      );
    }
    return script;
  }

  static List<String> _shellCommand(String? shell) => switch (shell) {
    null => const ['bash', '-e'],
    'bash' => const ['bash', '--noprofile', '--norc', '-eo', 'pipefail'],
    _ => throw StateError('Unsupported shell "$shell"'),
  };

  static Map<String, String> _envOf(YamlMap owner) => {
    for (final MapEntry(:key, :value)
        in (owner['env'] as YamlMap? ?? YamlMap()).entries)
      '$key': '$value',
  };
}
