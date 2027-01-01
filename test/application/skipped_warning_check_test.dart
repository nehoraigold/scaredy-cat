import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/warnings/skipped_warning_check.dart';
import 'package:scaredy_cat/domain/warnings/missed_warning.dart';

import '../fakes/fake_app_use.dart';
import '../fakes/recording_missed_warning_reporter.dart';
import '../fakes/scare_at.dart';
import '../fakes/skipped_warning_check_builder.dart';
import 'scare_warnings_rig.dart';

void main() {
  late FakeAppUse appUse;
  late RecordingMissedWarningReporter reporter;
  late SkippedWarningCheck check;

  setUp(() {
    appUse = FakeAppUse();
    reporter = RecordingMissedWarningReporter();
    check = buildSkippedWarningCheck(appUse: appUse, reporter: reporter);
  });

  void checkFinding({required bool skipped, bool hasNotifications = false}) =>
      check.afterCheck(hasSkipped: skipped, hasNotifications: hasNotifications);

  void leaveAndComeBack() => appUse
    ..leave()
    ..comeBack();

  for (final hasNotifications in [true, false]) {
    final suffix = hasNotifications ? 'with' : 'without';

    test('#544 AC-31: no skip is never reported, $suffix notifications', () {
      checkFinding(skipped: false, hasNotifications: hasNotifications);
      appUse.leave();
      checkFinding(skipped: false, hasNotifications: hasNotifications);
      appUse.comeBack();
      checkFinding(skipped: false, hasNotifications: hasNotifications);

      expect(reporter.reported, isEmpty);
    });

    test('#544 AC-32: a skip while in use is reported, $suffix '
        'notifications', () {
      checkFinding(skipped: true, hasNotifications: hasNotifications);

      expect(reporter.reported, [MissedWarning.whileInUse]);
    });

    final expected = [if (hasNotifications) MissedWarning.whileAway];

    test('#544 AC-33: a skip after leaving and coming back, $suffix '
        'notifications, reports $expected', () {
      leaveAndComeBack();
      checkFinding(skipped: true, hasNotifications: hasNotifications);

      expect(reporter.reported, expected);
    });

    test('#544 AC-34: a check while away does not make a skip after coming '
        'back count as in use, $suffix notifications', () {
      appUse.leave();
      checkFinding(skipped: false, hasNotifications: hasNotifications);
      appUse.comeBack();
      checkFinding(skipped: true, hasNotifications: hasNotifications);

      expect(reporter.reported, expected);
    });

    test('#544 AC-35: a skip found while away counts as away, $suffix '
        'notifications', () {
      appUse.leave();
      checkFinding(skipped: false, hasNotifications: hasNotifications);
      checkFinding(skipped: true, hasNotifications: hasNotifications);

      expect(reporter.reported, expected);
    });
  }

  test('#544 AC-35: an app that was never in use counts as away', () {
    final away = FakeAppUse()..leave();

    buildSkippedWarningCheck(
      appUse: away,
      reporter: reporter,
    ).afterCheck(hasSkipped: true, hasNotifications: true);

    expect(reporter.reported, [MissedWarning.whileAway]);
  });

  test('#544 AC-36: after coming back and one check, a skip counts as in use '
      'again', () {
    leaveAndComeBack();
    checkFinding(skipped: false);
    checkFinding(skipped: true);

    expect(reporter.reported, [MissedWarning.whileInUse]);
  });

  test('#544 AC-37: disposing it disposes its app use', () {
    check.dispose();

    expect(appUse.isDisposed, isTrue);
  });

  group('#544 AC-37: PreferredScareWarnings', () {
    test('warns first and reports the skip after', () {
      final rig = ScareWarningsRig([10, 20]);
      final reportedWhenWarning = <List<MissedWarning>>[];
      rig.alert.onWarn = (_) =>
          reportedWhenWarning.add([...rig.missedWarnings.reported]);

      expect(rig.warnAt(seconds(20)), isTrue);

      expect(reportedWhenWarning, [isEmpty]);
      expect(rig.missedWarnings.reported, [MissedWarning.whileInUse]);
    });

    test('runs the check every time, and still warns after a skip', () {
      final rig = ScareWarningsRig([10, 30]);

      rig.appUse
        ..leave()
        ..comeBack();
      rig.warnAt(seconds(5));
      rig.warnAt(seconds(20));
      rig.warnAt(seconds(30));

      // Counted as in use only because the check at 5 s ran too.
      expect(rig.missedWarnings.reported, [MissedWarning.whileInUse]);
      expect(rig.warnedTimes, [seconds(30)]);
    });

    test('tells it whether notifications took over a scare', () {
      final rig = ScareWarningsRig([10, 20])
        ..warnings.leaveToNotifications({seconds(10)});

      rig.appUse
        ..leave()
        ..comeBack();
      rig.warnAt(seconds(30));

      expect(rig.missedWarnings.reported, [MissedWarning.whileAway]);
    });
  });
}
