/// What a workflow step did when it ran against the fake commands.
final class StepResult {
  const StepResult({
    required this.exitCode,
    required this.log,
    required this.errors,
    required this.outputs,
    required this.commands,
  });

  static const _reads = [
    'gh api ',
    'gh pr list ',
    'gh pr view ',
    'gh issue list ',
    'gh issue view ',
    'date ',
  ];

  final int exitCode;

  /// Standard output, which Actions shows as the step's log.
  final String log;

  /// Standard error.
  final String errors;

  /// What the step wrote to `$GITHUB_OUTPUT`.
  final Map<String, String> outputs;

  /// Every call to a fake command, in order, with its arguments.
  final List<String> commands;

  /// The [commands] that change something on GitHub.
  List<String> get writes =>
      commands.where((command) => !_reads.any(command.startsWith)).toList();
}
