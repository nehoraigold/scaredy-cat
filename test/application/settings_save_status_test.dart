import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

Future<void> _succeeds() async {}

Future<void> _fails() async => throw const PreferenceWriteFailure();

void main() {
  late SettingsSaveStatus status;
  late int notifications;

  setUp(() {
    status = SettingsSaveStatus();
    notifications = 0;
    status.addListener(() => notifications++);
  });

  tearDown(() => status.dispose());

  test('starts with no failure', () {
    expect(status.hasFailed, isFalse);
  });

  test(
    'AC-12: a save that succeeds keeps no failure and notifies nobody',
    () async {
      await status.save(_succeeds);

      expect(status.hasFailed, isFalse);
      expect(notifications, 0);
    },
  );

  test(
    'AC-12: a failed write sets the failure, notifies once, never throws',
    () async {
      await expectLater(status.save(_fails), completes);

      expect(status.hasFailed, isTrue);
      expect(notifications, 1);
    },
  );

  test('a read failure counts as a failed save too', () async {
    await status.save(() async => throw const PreferenceReadFailure());

    expect(status.hasFailed, isTrue);
  });

  test(
    'AC-13: a success after a failure clears it and notifies once',
    () async {
      await status.save(_fails);
      notifications = 0;

      await status.save(_succeeds);

      expect(status.hasFailed, isFalse);
      expect(notifications, 1);
    },
  );

  test('AC-13: two failures in a row notify once', () async {
    await status.save(_fails);
    await status.save(_fails);

    expect(notifications, 1);
  });

  test('#247 AC-12: clear forgets a failure and notifies once', () async {
    await status.save(_fails);
    notifications = 0;

    status
      ..clear()
      ..clear();

    expect(status.hasFailed, isFalse);
    expect(notifications, 1);
  });

  test('#247 AC-12: clear with no failure notifies nobody', () {
    status.clear();

    expect(status.hasFailed, isFalse);
    expect(notifications, 0);
  });

  test('an Error from the save is a bug, so it propagates', () async {
    await expectLater(
      status.save(() async => throw StateError('bug')),
      throwsStateError,
    );
    expect(status.hasFailed, isFalse);
  });

  // The first save starts first but finishes last, so its outcome wins.
  group('E-3: overlapping saves keep the outcome of the last to finish', () {
    test('a slow failure after a quick success shows the failure', () async {
      final slow = Completer<void>();
      final slowSave = status.save(() => slow.future);
      await status.save(_succeeds);

      slow.completeError(const PreferenceWriteFailure());
      await slowSave;

      expect(status.hasFailed, isTrue);
    });

    test('a slow success after a quick failure clears it', () async {
      final slow = Completer<void>();
      final slowSave = status.save(() => slow.future);
      await status.save(_fails);
      expect(status.hasFailed, isTrue);

      slow.complete();
      await slowSave;

      expect(status.hasFailed, isFalse);
    });
  });
}
