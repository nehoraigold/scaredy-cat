import 'package:flutter_test/flutter_test.dart';

import 'deploy_result.dart';
import 'deploy_runner.dart';
import 'deploy_scenario.dart';

const _watchApp = {watchAppFolder};

/// The fake `fvm` fails, so a run that passes every check ends at the build.
void _expectReachedBuild(DeployResult result) {
  expect(result.log, contains('BUILDING:'), reason: result.errors);
  expect(result.errors, contains('ERROR [build]'));
  expect(result.errors, isNot(contains('watch')));
  expect(result.startedBuild, isTrue);
}

void _expectStopped(DeployResult result, {required String error}) {
  expect(result.exitCode, isNot(0));
  expect(result.errors, contains(error));
  expect(result.log, isNot(contains('BUILDING:')));
  expect(result.startedBuild, isFalse);
  expect(result.leftFilesBehind, isFalse);
}

void main() {
  for (final (target, scenario) in [
    (
      'main',
      const DeployScenario(
        mainFolders: {watchTestsFolder},
        sdkVersions: {'iphoneos': '26.5'},
        runtimes: {'iOS 26.5'},
      ),
    ),
    (
      'a PR',
      const DeployScenario(
        prFolders: {watchTestsFolder},
        sdkVersions: {'iphoneos': '26.5'},
        runtimes: {'iOS 26.5'},
      ),
    ),
  ]) {
    test('#519 AC-5: $target without a watch app needs no watchOS', () async {
      _expectReachedBuild(await runDeploy(scenario));
    });
  }

  for (final (target, scenario) in [
    ('main', const DeployScenario(mainFolders: _watchApp)),
    ('a PR', const DeployScenario(prFolders: _watchApp)),
  ]) {
    test('#519 AC-6: $target with a watch app builds when the watchOS platform '
        'is installed', () async {
      _expectReachedBuild(await runDeploy(scenario));
    });
  }

  for (final (problem, runtimes) in [
    ('no watchOS runtime', {'iOS 26.5'}),
    ('only another watchOS version', {'iOS 26.5', 'watchOS 26.4'}),
  ]) {
    test('#519 AC-7: a watch app with $problem stops before the '
        'build', () async {
      final result = await runDeploy(
        DeployScenario(mainFolders: _watchApp, runtimes: runtimes),
      );

      _expectStopped(
        result,
        error:
            "ERROR [watch-platform]: Xcode's watchOS 26.5 platform isn't "
            "installed or isn't mounted",
      );
    });
  }

  test("#519 AC-8: a PR's own watch app counts, though main and the checkout "
      'have none', () async {
    final result = await runDeploy(
      const DeployScenario(prFolders: _watchApp, runtimes: {'iOS 26.5'}),
    );

    _expectStopped(result, error: 'ERROR [watch-platform]');
  });

  for (final (place, scenario) in [
    (
      'uncommitted in the checkout',
      const DeployScenario(
        uncommittedFolders: _watchApp,
        runtimes: {'iOS 26.5'},
      ),
    ),
    (
      'on main',
      const DeployScenario(
        mainFolders: _watchApp,
        prFolders: {},
        runtimes: {'iOS 26.5'},
      ),
    ),
  ]) {
    test('#519 AC-8: a watch app that is only $place is ignored', () async {
      _expectReachedBuild(await runDeploy(scenario));
    });
  }

  for (final (app, folders) in [
    ('with a watch app', _watchApp),
    ('without a watch app', const <String>{}),
  ]) {
    test('#519 AC-9: a commit $app needs the iOS platform', () async {
      final result = await runDeploy(
        DeployScenario(
          mainFolders: folders,
          runtimes: const {'iOS 26.4', 'watchOS 26.5'},
        ),
      );

      _expectStopped(
        result,
        error:
            "ERROR [ios-platform]: Xcode's iOS 26.5 platform isn't installed "
            "or isn't mounted",
      );
    });
  }

  for (final (missingSdk, otherSdk, error) in [
    ('iphoneos', 'watchos', 'ERROR [ios-platform]'),
    ('watchos', 'iphoneos', 'ERROR [watch-platform]'),
  ]) {
    test('#519 AC-10: an unreadable $missingSdk SDK version is never a silent '
        'exit', () async {
      final result = await runDeploy(
        DeployScenario(mainFolders: _watchApp, sdkVersions: {otherSdk: '26.5'}),
      );

      _expectStopped(result, error: error);
    });
  }
}
