import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/diagnostics/native_crash_report_builder.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_kind.dart';

import '../fakes/fake_crash_channel.dart';
import '../fakes/ios_call_stacks.dart';

final _noon = DateTime.utc(2027, 1, 1, 12);
const _thisBuild = BuildInfo(
  versionName: '2.0.0',
  buildNumber: 9,
  commit: 'abc1234',
);
const _android = NativeCrashReportBuilder(
  platform: 'android',
  build: _thisBuild,
);
const _ios = NativeCrashReportBuilder(platform: 'ios', build: _thisBuild);

void main() {
  for (final (signal, name) in [(11, 'signal 11'), (null, 'unknown')]) {
    test('#544 AC-22: an iOS crash with signal $signal is named '
        '$name', () {
      final crash = _ios.fromIos(iosCrash(_noon, signal: signal))!;

      expect(crash.report.name, name);
      expect(crash.report.kind, DiagnosticKind.crash);
      expect(crash.report.platform, 'ios');
      expect(crash.notBefore, _noon);
    });
  }

  test('#544 AC-22: signal 9, which closes an app on iOS, is no crash', () {
    expect(_ios.fromIos(iosCrash(_noon, signal: 9)), isNull);
  });

  for (final (signal, name) in [
    (null, 'uncaught exception'),
    (11, 'signal 11'),
  ]) {
    test('#544 AC-23: an Android crash with signal $signal is named $name, '
        'with no frames', () {
      final crash = _android.fromAndroid(androidCrash(_noon, signal: signal))!;

      expect(crash.report.name, name);
      expect(crash.report.kind, DiagnosticKind.crash);
      expect(crash.report.platform, 'android');
      expect(crash.report.frames, isEmpty);
      expect(crash.notBefore, _noon);
    });
  }

  test('#544 AC-24: an iOS report names the build that crashed, and no '
      'commit', () {
    final crash = _ios.fromIos(iosCrash(_noon, version: '1.4.0', build: '5'))!;

    expect(
      crash.report.build,
      const BuildInfo(versionName: '1.4.0', buildNumber: 5),
    );
  });

  test('#544 AC-24: an iOS build number that is not one is left out', () {
    final crash = _ios.fromIos(iosCrash(_noon, build: 'five'))!;

    expect(crash.report.build, const BuildInfo(versionName: '1.0.0'));
  });

  test('#544 AC-24: an Android report names this build only when it is the '
      'one that crashed', () {
    BuildInfo buildOf({required bool isCurrentBuild}) => _android
        .fromAndroid(androidCrash(_noon, isCurrentBuild: isCurrentBuild))!
        .report
        .build;

    expect(buildOf(isCurrentBuild: true), _thisBuild);
    expect(buildOf(isCurrentBuild: false), BuildInfo.unknown);
  });

  test('#544 AC-25: an iOS report has the frames of its call stack', () {
    final crash = _ios.fromIos(
      iosCrash(
        _noon,
        callStack: iosCallStack([
          iosThread([iosFrame('Runner', uuid: 'A1', offset: 12)]),
        ]),
      ),
    )!;

    expect(crash.report.frames, ['Runner (A1:12)']);
  });

  test('#544 AC-26: an iOS crash whose stack is missing or unreadable is '
      'still reported, with no frames', () {
    for (final callStack in [null, 'not JSON']) {
      final crash = _ios.fromIos(iosCrash(_noon, callStack: callStack))!;

      expect(crash.report.name, 'signal 11');
      expect(crash.report.frames, isEmpty);
    }
  });

  test('#544 AC-26: a long version is cut to 200 characters', () {
    final crash = _ios.fromIos(iosCrash(_noon, version: '1' * 500))!;

    expect(crash.report.build.versionName, '1' * 200);
  });
}
