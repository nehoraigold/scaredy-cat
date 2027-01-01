import 'dart:io';

const _flutterPin = '.github/actions/setup-flutter/action.yml';
const _firstCommit = 'first';

/// The owner's checkout and its origin, which has commits that the checkout
/// hasn't fetched yet.
final class DeployRepository {
  DeployRepository.create(Directory root, {required this._environment})
    : _origin = Directory('${root.path}/origin'),
      checkout = Directory('${root.path}/checkout') {
    _origin.createSync();
    _git(_origin, ['init', '-q', '-b', 'main']);
    final pin = File('${_origin.path}/$_flutterPin');
    pin.parent.createSync(recursive: true);
    File(_flutterPin).copySync(pin.path);
    _commitAll('First');
    _git(_origin, ['tag', _firstCommit]);
    _git(root, ['clone', '-q', _origin.path, checkout.path]);
  }

  final Directory _origin;
  final Directory checkout;
  final Map<String, String> _environment;

  /// Adds [folders] to the first commit on [branch] of the origin, and returns
  /// the new commit.
  String commit(String branch, Set<String> folders) {
    _git(_origin, ['checkout', '-q', '-B', branch, _firstCommit]);
    addFolders(folders, to: _origin);
    _commitAll('Change $branch');
    return _git(_origin, ['rev-parse', 'HEAD']).trim();
  }

  /// Git only tracks files, so each folder gets one.
  void addFolders(Set<String> folders, {required Directory to}) {
    for (final folder in folders) {
      File('${to.path}/$folder/App.swift').createSync(recursive: true);
    }
  }

  int get worktreeCount => 'worktree '
      .allMatches(_git(checkout, ['worktree', 'list', '--porcelain']))
      .length;

  void _commitAll(String message) {
    _git(_origin, ['add', '--all']);
    _git(_origin, ['commit', '-q', '--allow-empty', '-m', message]);
  }

  String _git(Directory folder, List<String> arguments) {
    final result = Process.runSync(
      'git',
      arguments,
      workingDirectory: folder.path,
      environment: _environment,
      includeParentEnvironment: false,
    );
    if (result.exitCode != 0) throw StateError('git: ${result.stderr}');
    return result.stdout as String;
  }
}
