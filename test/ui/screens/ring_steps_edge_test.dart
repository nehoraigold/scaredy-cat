import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_drag_controller.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';

import '../../fakes/held_read_preference_store.dart';
import '../../fakes/long_movies.dart';
import '../app_harness.dart';
import '../record_platform_messages.dart';
import '../timer_harness.dart';
import '../watch_movie.dart';
import 'ring_marks_harness.dart' show spoilerFreeOf;
import 'ring_steps_harness.dart';
import 'timer_ring_harness.dart' show timerPlayback;

void main() {
  testWidgets('AC-5: decrease stops at 0:00:00 and is not offered there', (
    tester,
  ) async {
    final app = await startAt(tester, minutes(3));

    await decrease(tester);
    expect(app.clock.elapsed, Duration.zero);

    for (final position in [Duration.zero, const Duration(milliseconds: 500)]) {
      await tickTo(tester, app, position);
      expectSteps(
        tester,
        value: '0%, 3 jump scares ahead',
        increased: '5%, 3 jump scares ahead',
        decreased: null,
      );
    }
  });

  testWidgets('AC-6: increase is offered only while it lands before the '
      'runtime', (tester) async {
    final app = await startAt(tester, minutes(94, 59));

    await increase(tester);
    expect(app.clock.elapsed, minutes(99, 59));
    expect(timerPlayback(tester).status, PlaybackStatus.playing);

    for (final (position, value, decreased) in [
      (minutes(95), '95%', '90%'),
      (minutes(99, 59), '100%', '95%'),
    ]) {
      await tickTo(tester, app, position);
      expectSteps(
        tester,
        value: '$value, no jump scares ahead',
        increased: null,
        decreased: '$decreased, no jump scares ahead',
      );
    }
  });

  testWidgets('AC-7: an increase still offered from before the clock moved on '
      'does nothing', (tester) async {
    final app = await startAt(tester, minutes(94, 59));
    final announced = recordAnnouncements(tester);
    app.clock.tickAt(minutes(95, 1));

    await increase(tester);

    expect(app.clock.elapsed, minutes(95, 1));
    expect(timerPlayback(tester).status, PlaybackStatus.playing);
    expect(announced, isEmpty);
  });

  testWidgets('AC-7: of two increases in one frame, the one that would finish '
      'the movie does nothing', (tester) async {
    final app = await startAt(tester, minutes(90));
    final announced = recordAnnouncements(tester);

    swipeUp(tester);
    await increase(tester);

    expect(app.clock.elapsed, minutes(95));
    expect(announced, ['Moved to 1:35:00']);
  });

  testWidgets('AC-8: with no runtime, increase stops at the last scare and is '
      'not offered from there', (tester) async {
    final app = await startAt(tester, minutes(47), movie: endlessMovie);

    await increase(tester);
    app.clock.emitTick();
    expect(app.clock.elapsed, minutes(50));
    expect(app.alert.warned, isEmpty);
    expect(timerPlayback(tester).status, PlaybackStatus.playing);

    for (final (position, decreased) in [
      (minutes(50), '90%, 1 jump scare ahead'),
      (minutes(55), '100%, no jump scares ahead'),
    ]) {
      await tickTo(tester, app, position);
      expectSteps(
        tester,
        value: '100%, no jump scares ahead',
        increased: null,
        decreased: decreased,
      );
    }

    await decrease(tester);
    expect(app.clock.elapsed, minutes(50));
  });

  testWidgets('AC-9: a finished movie offers no step', (tester) async {
    await startAt(tester, minutes(100));

    expectSteps(
      tester,
      value: '100%, no jump scares ahead',
      increased: null,
      decreased: null,
    );
  });

  testWidgets('AC-9: with no runtime, turning spoiler-free on takes both '
      'steps away at once, and off brings them back', (tester) async {
    await startAt(tester, minutes(25), movie: endlessMovie, spoilerFree: true);
    void expectNoSteps() =>
        expectSteps(tester, value: '50%', increased: null, decreased: null);
    expectNoSteps();

    for (final isOn in [false, true]) {
      await spoilerFreeOf(tester).choose(value: isOn);
      await tester.pump();

      isOn
          ? expectNoSteps()
          : expectSteps(
              tester,
              value: '50%, 2 jump scares ahead',
              increased: '60%, 1 jump scare ahead',
              decreased: '40%, 2 jump scares ahead',
            );
    }
  });

  testWidgets('AC-9: with no runtime, no step is offered before the saved '
      'spoiler-free choice is read', (tester) async {
    final store = HeldReadPreferenceStore(SpoilerFreePreference.key);
    await store.writeBool(SpoilerFreePreference.key, value: false);
    final app = AppHarness([endlessMovie], preferenceStore: store);
    await app.pump(tester);
    await app.openMovie(tester, endlessMovie.title);
    await watchMovie(tester);
    await tickTo(tester, app, minutes(25));

    expectSteps(tester, value: '50%', increased: null, decreased: null);

    store.release();
    await tester.pumpAndSettle();
  });

  testWidgets('AC-13: while held, no step is offered', (tester) async {
    final app = await startAt(tester, minutes(27));
    final announced = recordAnnouncements(tester);
    tester
        .element(find.byType(MaterialApp))
        .read<PlaybackDragController>()
        .grab();
    await tester.pump();

    final ring = find.semantics
        .byLabel(TimerRing.semanticsLabel)
        .evaluate()
        .single
        .getSemanticsData();
    expect(ring.hasAction(SemanticsAction.increase), isFalse);
    expect(ring.hasAction(SemanticsAction.decrease), isFalse);
    expect(app.clock.elapsed, minutes(27));
    expect(announced, isEmpty);
  });
}
