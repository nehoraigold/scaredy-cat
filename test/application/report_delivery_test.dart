import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import '../fakes/report_builder.dart';
import 'crash_reports_rig.dart';

void main() {
  late CrashReportsRig rig;

  setUp(() async => rig = await CrashReportsRig.started());

  test('#543 AC-36: a failed send is retried only for a new report, the app '
      'coming back or playback stopping', () async {
    rig.sender.accepts = false;
    await rig.raise('First');
    expect(rig.sender.requests, hasLength(1));

    rig.playback
      ..tick()
      ..tick();
    await pumpEventQueue(times: 200);
    expect(rig.sender.requests, hasLength(1), reason: 'a tick is no reason');

    await rig.raise('Second');
    expect(rig.sender.requests, hasLength(2));

    rig.visibility
      ..hide()
      ..show();
    await pumpEventQueue();
    expect(rig.sender.requests, hasLength(3));

    rig.playback.play();
    await pumpEventQueue();
    expect(rig.sender.requests, hasLength(3));
    rig.playback.pause();
    await pumpEventQueue();
    expect(rig.sender.requests, hasLength(4));

    rig.playback.finish();
    await pumpEventQueue();
    expect(rig.sender.requests, hasLength(4), reason: 'it had stopped before');
  });

  for (final (name, stop) in [
    ('pausing', () => rig.playback.pause()),
    ('finishing', () => rig.playback.finish()),
    ('ending the movie', () => rig.playback.reset()),
  ]) {
    test('#543 AC-37: nothing is sent while playing, then $name sends it all '
        'in one request', () async {
      rig.playback.play();
      await rig.raise('First');
      await rig.raise('Second');
      rig.visibility
        ..hide()
        ..show();
      await pumpEventQueue();
      expect(rig.sender.requests, isEmpty);

      stop();
      await pumpEventQueue();

      expect(rig.sender.sentNames, [
        ['First', 'Second'],
      ]);
    });
  }

  test('#543 AC-37: nothing is sent while the app is hidden', () async {
    rig.visibility.hide();
    rig.playback.play();
    await rig.raise('First');
    rig.playback.pause();
    await pumpEventQueue();
    expect(rig.sender.requests, isEmpty);

    rig.visibility.show();
    await pumpEventQueue();

    expect(rig.sender.requests, hasLength(1));
  });

  test('#543 AC-38: reports that arrive during a send go out next, never in '
      'a second request at once', () async {
    rig.sender.holdsAnswers = true;
    await rig.raise('First');
    await rig.raise('Second');
    rig.visibility
      ..hide()
      ..show();
    await pumpEventQueue();
    expect(rig.sender.requests, hasLength(1));

    rig.sender.answer(accepted: true);
    await pumpEventQueue();

    expect(rig.sender.sentNames, [
      ['First'],
      ['Second'],
    ]);
  });

  for (final accepted in [true, false]) {
    test('#543 AC-39: turned off during a send, '
        '${accepted ? 'a success' : 'a failure'} brings nothing '
        'back', () async {
      rig.sender.holdsAnswers = true;
      await rig.raise('First');

      await rig.turn(on: false);
      rig.sender.answer(accepted: accepted);
      await pumpEventQueue();

      expect(rig.queue.unsent, isEmpty);
      expect(await rig.savedQueue(), isNull);
      expect(rig.sender.requests, hasLength(1));
    });
  }

  test('#543 AC-39: a success for the old request keeps the same failure '
      'recorded after off and on', () async {
    rig.sender.holdsAnswers = true;
    await rig.raise('First');
    await rig.turn(on: false);
    await rig.turn(on: true);
    await rig.raise('First');

    rig.sender.answer(accepted: true);
    await pumpEventQueue();
    expect(rig.sender.requests, hasLength(2), reason: 'the new one is sent');

    rig.sender.answer(accepted: true);
    await pumpEventQueue();
    expect(rig.queue.unsent, isEmpty);
  });

  test('#543 AC-40: a sender that throws an Error gets at most one more '
      'attempt, and a later trigger sends again', () async {
    final uncaught = <Object>[];
    late final Zone guarded;
    await runZonedGuarded(
      () async {
        guarded = Zone.current;
        rig = await CrashReportsRig.started();
        rig.sender.error = StateError('a bug');
        await rig.raise('First');
      },
      (error, _) {
        uncaught.add(error);
        guarded.run(() => rig.source.raise(buildReport(name: 'SenderBug')));
      },
    );
    await pumpEventQueue();
    expect(rig.sender.requests, hasLength(2));
    expect(uncaught, hasLength(2));

    rig.sender.error = null;
    rig.visibility.show();
    await pumpEventQueue();

    expect(rig.sender.sentNames.last, ['First', 'SenderBug']);
    expect(rig.queue.unsent, isEmpty);
  });
}
