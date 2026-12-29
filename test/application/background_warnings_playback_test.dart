import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/scare_filter.dart';
import 'package:scaredy_cat/domain/warned_scares.dart';

import '../fakes/scare_at.dart';
import 'background_warnings_rig.dart';

Iterable<String> _importsOf(String path) =>
    File(path)
        .readAsLinesSync()
        .where((line) => line.startsWith('import '))
        .toList();

void main() {
  test('AC-1: BackgroundWarnings imports no concrete application class', () {
    final imports = _importsOf('lib/application/background_warnings.dart');

    expect(imports, contains(contains('application/warning_playback.dart')));
    expect(imports, isNot(contains(contains('playback_controller.dart'))));
  });

  test('AC-2: the rig builds BackgroundWarnings over the fake playback', () {
    final source = File('test/application/background_warnings_rig.dart')
        .readAsStringSync();

    expect(source, contains('FakeWarningPlayback'));
    expect(source, isNot(contains('PlaybackRig')));
    expect(source, isNot(contains('PlaybackController')));
  });

  group('E-6: a filter or lead change', () {
    final changes = <String, void Function(BackgroundWarningsRig)>{
      'filter': (rig) => rig.playback.scareFilter = ScareFilter.majorOnly,
      'lead': (rig) => rig.playback.leadTime = seconds(5),
    };
    for (final MapEntry(key: name, value: change) in changes.entries) {
      test('$name while paused schedules nothing', () {
        final rig = BackgroundWarningsRig([seconds(30)]);
        rig.playback.play();
        rig.visibility.hide();
        rig.playback.pause();
        change(rig);

        expect(rig.scheduler.calls.last, isNull);
        expect(rig.scheduler.scheduled, hasLength(1));
      });
    }
  });

  test('E-7: seek, pause and play in one tick end with one set', () {
    final rig = BackgroundWarningsRig([seconds(30), seconds(60)]);
    rig.playback.play();
    rig.visibility.hide();
    rig.playback.moveTo(seconds(40));
    rig.playback.pause();
    rig.playback.play();

    expect(rig.scheduler.pending, rig.momentsOf([seconds(60)]));
    expect(rig.scheduler.scheduled.last, rig.scheduler.pending);
  });

  test('E-8: a notification with nothing changed adds no warnings', () {
    final rig = BackgroundWarningsRig([seconds(30)]);
    rig.playback.play();
    rig.visibility.hide();
    for (var i = 0; i < 5; i++) {
      rig.playback.tick();
    }

    expect(rig.scheduler.scheduled, hasLength(1));
  });

  group('E-4: after the last scare warned', () {
    test('hiding schedules nothing', () {
      final rig = BackgroundWarningsRig([seconds(30)]);
      rig.playback.play();
      rig.tickAt(seconds(30));
      rig.playback.warned = WarnedScares.none.movedForwardTo(seconds(30));
      rig.visibility.hide();

      expect(rig.scheduler.pending, isEmpty);
    });

    test('finishing cancels what was pending', () {
      final rig = BackgroundWarningsRig([seconds(30)]);
      rig.playback.play();
      rig.visibility.hide();
      rig.tickAt(seconds(31));
      rig.playback.finish();

      expect(rig.scheduler.calls.last, isNull);
      expect(rig.scheduler.pending, isEmpty);
    });
  });
}
