import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/usage_data_preference.dart';

import '../fakes/earlier_run.dart';
import '../fakes/held_read_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';
import 'usage_rig.dart';

void main() {
  test('#536 AC-21: after a failed read nothing is recorded or sent and the '
      'saved events are deleted, until it is turned on', () async {
    final rig = await UsageRig.started(
      store: InMemoryPreferenceStore(usageLeftByEarlierRun(['earlier']))
        ..failingReads.add(UsageDataPreference.key),
    );
    await rig.changeSetting();
    expect(rig.preference.isOn, isFalse);
    expect(rig.sender.requests, isEmpty);
    expect(await rig.saved(), isEmpty);

    await rig.turn(on: true);
    await rig.changeSetting();

    expect(rig.sender.sentNames, [
      [settingEvent],
    ]);
  });

  test('#536 AC-22: until the saved on is read it counts as off and events '
      'are dropped, then old and new ones are sent', () async {
    final store = HeldReadPreferenceStore(
      UsageDataPreference.key,
      usageLeftByEarlierRun(['earlier']),
    );
    final rig = UsageRig(store);
    await rig.changeSetting();
    expect(rig.preference.isOn, isFalse);
    expect(rig.sender.requests, isEmpty);

    store.release();
    await pumpEventQueue();
    await rig.changeSetting();

    expect(rig.sender.sentNames, [
      ['earlier'],
      [settingEvent],
    ]);
  });

  test('#536 AC-25: turning it off deletes the events, adds none, and only '
      'events from after it is on again are sent', () async {
    final rig = await UsageRig.offline();
    await rig.changeSetting();
    await rig.changeSetting();
    expect(await rig.saved(), [settingEvent, settingEvent]);

    await rig.turn(on: false);
    expect(rig.queued, isEmpty);
    expect(await rig.saved(), isEmpty);

    rig.sender
      ..requests.clear()
      ..accepts = true;
    await rig.changeSetting();
    await rig.turn(on: true);
    expect(rig.sender.requests, isEmpty);
    await rig.changeSetting();

    expect(rig.sender.sentNames, [
      [settingEvent],
    ]);
  });

  for (final accepted in [true, false]) {
    final answer = accepted ? 'an accepted' : 'a failed';

    test('#536 AC-26: turned off during a send, $answer answer brings nothing '
        'back', () async {
      final rig = await UsageRig.started();
      rig.sender.holdsAnswers = true;
      await rig.changeSetting();

      await rig.turn(on: false);
      rig.sender.answer(accepted: accepted);
      await pumpEventQueue();

      expect(rig.queued, isEmpty);
      expect(await rig.saved(), isEmpty);
      expect(rig.sender.requests, hasLength(1));
    });

    test('#536 AC-26: an event from after off and on survives $answer answer '
        'to the earlier send', () async {
      final rig = await UsageRig.started();
      rig.sender.holdsAnswers = true;
      await rig.changeSetting();
      await rig.turn(on: false);
      await rig.turn(on: true);
      await rig.changeSetting();

      rig.sender.answer(accepted: accepted);
      await pumpEventQueue();

      expect(rig.queued, [settingEvent]);
      expect(await rig.saved(), [settingEvent]);
    });
  }

  test('a run that ends before the saved on is read records nothing', () async {
    final store = HeldReadPreferenceStore(
      UsageDataPreference.key,
      usageLeftByEarlierRun(['earlier']),
    );
    final rig = UsageRig(store)..close();

    store.release();
    await pumpEventQueue();

    expect(rig.sender.requests, isEmpty);
    expect(await rig.saved(), ['earlier']);
  });
}
