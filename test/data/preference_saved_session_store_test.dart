import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/playback/preference_saved_session_store.dart';
import 'package:scaredy_cat/domain/playback/saved_session_store_failure.dart';

import '../fakes/in_memory_preference_store.dart';
import '../fakes/report_capture.dart';
import '../fakes/saved_session_builder.dart';

void main() {
  late InMemoryPreferenceStore preferences;
  late PreferenceSavedSessionStore store;

  setUp(() {
    preferences = InMemoryPreferenceStore();
    store = PreferenceSavedSessionStore(preferences);
  });

  test('what was written last is read back, until it is removed', () async {
    await store.write(buildSavedSession(movieId: 'a'));
    await store.write(buildSavedSession(movieId: 'b'));
    expect((await store.read())?.movieId, 'b');

    await store.remove();

    expect(await store.read(), isNull);
  });

  test('AC-25: a failed read throws the read failure', () async {
    preferences.failReads = true;

    await expectLater(store.read(), throwsA(isA<SavedSessionReadFailure>()));
  });

  test('AC-25: a failed write or removal throws the write failure', () async {
    preferences.failWrites = true;
    final throwsWriteFailure = throwsA(isA<SavedSessionWriteFailure>());

    await expectLater(store.write(buildSavedSession()), throwsWriteFailure);
    await expectLater(store.remove(), throwsWriteFailure);
  });

  test('AC-25: removing with nothing saved succeeds', () async {
    await expectLater(store.remove(), completes);
  });

  test('AC-28: nothing saved reads as null with no report', () async {
    final reports = captureReports();

    expect(await store.read(), isNull);
    expect(reports, isEmpty);
  });

  test(
    'AC-28: an unusable session is reported once and reads as null',
    () async {
      final reports = captureReports();
      for (final text in ['not JSON', '[]', '"x"', 'null', '{}']) {
        await preferences.writeString(
          PreferenceSavedSessionStore.key,
          value: text,
        );
        reports.clear();

        expect(await store.read(), isNull, reason: text);
        expect(reports, hasLength(1), reason: text);
        expect(reports.single.exception, isFormatException, reason: text);
      }
    },
  );
}
