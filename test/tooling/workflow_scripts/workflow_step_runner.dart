import 'dart:convert';
import 'dart:io';

import 'step_result.dart';
import 'workflow_step.dart';

const _fakeCommands = 'test/tooling/workflow_scripts/fake_bin';
const _checkedOutFolder = '.github';

/// A page that fails to load, after the pages before it were served.
const Object? failedPage = null;

/// Runs [step] in a new temporary folder, with the fake commands first on PATH.
/// If its job has a checkout, the folder has this repository's `.github/`.
///
/// [responses] maps a request (an API path with its query, `pr list`,
/// `pr view 5`, `issue list` or `issue view 5`) to its pages, which can end in a
/// [failedPage]. A request that isn't there fails. So does a `gh` command that
/// starts with one of [failingCommands], such as `run rerun 7`.
Future<StepResult> runWorkflowStep(
  WorkflowStep step, {
  required Map<String, String> context,
  required Map<String, List<Object?>> responses,
  Set<String> failingCommands = const {},
}) async {
  final folder = _StepFolder(
    Directory.systemTemp.createTempSync('workflow_step'),
  );
  try {
    folder.prepare(step, responses, failingCommands);
    final process = await Process.run(
      step.shell.first,
      [...step.shell.skip(1), folder.script.path],
      workingDirectory: folder.root.path,
      environment: {
        ...step.environment(context),
        'GITHUB_OUTPUT': folder.output.path,
        'PATH': '${folder.bin.path}:${Platform.environment['PATH']}',
      },
      // No real token may reach a script.
      includeParentEnvironment: false,
    );
    return folder.resultOf(process);
  } finally {
    folder.root.deleteSync(recursive: true);
  }
}

/// The files a step and the fake commands share.
final class _StepFolder {
  _StepFolder(this.root);

  final Directory root;

  Directory get bin => Directory('${root.path}/bin');
  File get script => _file('script.sh');
  File get output => _file('output');
  File get _commands => _file('commands');

  void prepare(
    WorkflowStep step,
    Map<String, List<Object?>> responses,
    Set<String> failingCommands,
  ) {
    script.writeAsStringSync(step.script);
    if (step.hasCheckout) _linkCheckout();
    output.createSync();
    _commands.createSync();
    _file('responses.json').writeAsStringSync(jsonEncode(responses));
    _file(
      'failing_commands',
    ).writeAsStringSync(failingCommands.map((command) => '$command\n').join());
    _copyFakeCommands();
  }

  StepResult resultOf(ProcessResult process) => StepResult(
    exitCode: process.exitCode,
    log: process.stdout as String,
    errors: process.stderr as String,
    outputs: {
      for (final line in output.readAsLinesSync())
        line.substring(0, line.indexOf('=')): line.substring(
          line.indexOf('=') + 1,
        ),
    },
    // Ends in a NUL, because an argument can hold newlines.
    commands: _commands.readAsStringSync().split('\x00')..removeLast(),
  );

  /// Links instead of copying, so a script runs with its committed file mode.
  void _linkCheckout() =>
      Link('${root.path}/$_checkedOutFolder')
          .createSync(Directory(_checkedOutFolder).absolute.path);

  void _copyFakeCommands() {
    bin.createSync();
    for (final fake in Directory(_fakeCommands).listSync().cast<File>()) {
      final copy = fake.copySync('${bin.path}/${fake.uri.pathSegments.last}');
      final chmod = Process.runSync('chmod', ['+x', copy.path]);
      if (chmod.exitCode != 0) throw StateError('${chmod.stderr}');
    }
  }

  File _file(String name) => File('${root.path}/$name');
}
