import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';

import '../fakes/in_memory_preference_store.dart';
import '../fakes/report_builder.dart';
import '../fakes/report_capture.dart';

void main() {
  late InMemoryPreferenceStore preferences;
  late PreferenceReportStore store;

  setUp(() {
    preferences = InMemoryPreferenceStore();
    store = PreferenceReportStore(preferences);
  });

  test('written reports are read back in order', () async {
    await store.write(differentReports(3));

    expect(namesOf(await store.read()), ['Error0', 'Error1', 'Error2']);
  });

  test('#543 AC-23: writing no reports removes the key', () async {
    await store.write([buildReport()]);
    expect(preferences.containsKey('unsent_crash_reports'), isTrue);

    await store.write(const []);

    expect(preferences.containsKey('unsent_crash_reports'), isFalse);
  });

  test('#543 AC-32: a failed read is empty and reports nothing', () async {
    final reported = captureReports();
    await store.write([buildReport()]);
    preferences.failReads = true;

    expect(await store.read(), isEmpty);
    expect(reported, isEmpty);
  });

  for (final saved in ['', 'not JSON', 'null', '[]', '{"reports": {}}']) {
    test('#543 AC-32: a saved "$saved" is empty and reports nothing', () async {
      final reported = captureReports();
      await preferences.writeString(PreferenceReportStore.key, value: saved);

      expect(await store.read(), isEmpty);
      expect(reported, isEmpty);
    });
  }

  test('#543 AC-33: a failed write or remove neither throws nor '
      'reports', () async {
    final reported = captureReports();
    preferences.failWrites = true;

    await store.write([buildReport()]);
    await store.write(const []);

    expect(reported, isEmpty);
  });
}
