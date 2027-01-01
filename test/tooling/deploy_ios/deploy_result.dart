/// What deploy.sh did when it ran against the fake Mac tools.
final class DeployResult {
  const DeployResult({
    required this.exitCode,
    required this.log,
    required this.errors,
    required this.startedBuild,
    required this.leftFilesBehind,
  });

  final int exitCode;

  /// Standard output.
  final String log;

  /// Standard error.
  final String errors;

  /// Whether it got as far as calling `fvm`, the first command of a build.
  final bool startedBuild;

  /// Whether its temporary worktree or folder is still there.
  final bool leftFilesBehind;
}
