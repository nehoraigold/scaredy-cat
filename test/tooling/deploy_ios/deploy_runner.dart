import 'dart:convert';
import 'dart:io';

import '../fake_commands.dart';
import 'deploy_repository.dart';
import 'deploy_result.dart';
import 'deploy_scenario.dart';

const _deployScript = '.claude/skills/deploy-ios/deploy.sh';
const _fakeCommands = 'test/tooling/deploy_ios/fake_bin';
const _prNumber = '5';

const _reachableIphone = {
  'hardwareProperties': {'deviceType': 'iPhone', 'udid': 'fake-iphone'},
  'connectionProperties': {
    'pairingState': 'paired',
    'tunnelState': 'connected',
  },
};

/// Runs the real deploy.sh in a temporary repository, with the fake Mac tools
/// first on PATH.
Future<DeployResult> runDeploy(DeployScenario scenario) async {
  final root = Directory.systemTemp.createTempSync('deploy_ios');
  try {
    final environment = _environmentIn(root);
    final repository = DeployRepository.create(root, environment: environment);
    _installMac(root, scenario);
    _addCommits(root, repository, scenario);
    final process = await Process.run(
      'bash',
      [File(_deployScript).absolute.path, if (_deploysPr(scenario)) _prNumber],
      workingDirectory: repository.checkout.path,
      environment: environment,
      includeParentEnvironment: false,
    );
    return _resultOf(process, root, repository);
  } finally {
    root.deleteSync(recursive: true);
  }
}

bool _deploysPr(DeployScenario scenario) => scenario.prFolders != null;

/// Nothing of the developer's own git settings may change a test.
Map<String, String> _environmentIn(Directory root) => {
  'PATH': '${root.path}/bin:${Platform.environment['PATH']}',
  'HOME': root.path,
  'GIT_CONFIG_NOSYSTEM': '1',
  for (final role in ['AUTHOR', 'COMMITTER']) ...{
    'GIT_${role}_NAME': 'Test',
    'GIT_${role}_EMAIL': 'test@example.com',
  },
};

void _installMac(Directory root, DeployScenario scenario) {
  installFakeCommands(from: _fakeCommands, bin: Directory('${root.path}/bin'));
  Directory('${root.path}/sdks').createSync();
  for (final MapEntry(key: sdk, value: version)
      in scenario.sdkVersions.entries) {
    File('${root.path}/sdks/$sdk').writeAsStringSync('$version\n');
  }
  File('${root.path}/runtimes').writeAsStringSync(
    scenario.runtimes.map((runtime) => '$runtime (build) - id\n').join(),
  );
  _writeJson(root, 'devices.json', {
    'result': {
      'devices': [_reachableIphone],
    },
  });
}

void _addCommits(
  Directory root,
  DeployRepository repository,
  DeployScenario scenario,
) {
  repository.commit('main', scenario.mainFolders);
  if (scenario.prFolders case final prFolders?) {
    _writeJson(root, 'pr_$_prNumber.json', {
      'headRefOid': repository.commit('pr', prFolders),
      'isCrossRepository': false,
    });
  }
  repository.addFolders(scenario.uncommittedFolders, to: repository.checkout);
}

void _writeJson(Directory root, String name, Map<String, Object?> content) =>
    File('${root.path}/$name').writeAsStringSync(jsonEncode(content));

DeployResult _resultOf(
  ProcessResult process,
  Directory root,
  DeployRepository repository,
) => DeployResult(
  exitCode: process.exitCode,
  log: process.stdout as String,
  errors: process.stderr as String,
  startedBuild: File('${root.path}/fvm_calls').existsSync(),
  leftFilesBehind:
      repository.worktreeCount > 1 ||
      Directory('${root.path}/work').existsSync(),
);
