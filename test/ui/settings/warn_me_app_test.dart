import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';

final _movie = movieWithScaresAt('Movie A', [seconds(30)]);

Future<AppHarness> _watching(WidgetTester tester, {int? storedSeconds}) async {
  final app = AppHarness([_movie]);
  if (storedSeconds != null) {
    await app.preferenceStore.writeInt(
      WarningLeadTimePreference.key,
      value: storedSeconds,
    );
  }
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  await watchMovie(tester);
  return app;
}

Future<void> _tickAt(WidgetTester tester, AppHarness app, int second) async {
  app.clock.tickAt(seconds(second));
  await tester.pump();
}

void main() {
  testWidgets('AC-2, AC-9: on a fresh install the app warns 3 s early', (
    tester,
  ) async {
    final app = await _watching(tester);

    await _tickAt(tester, app, 26);
    expect(app.alert.warned, isEmpty);
    await _tickAt(tester, app, 27);

    expect(app.alert.warned, [_movie.jumpScares.single]);
  });

  testWidgets('AC-3, AC-11: a stored 10 s makes the app warn 10 s early', (
    tester,
  ) async {
    final app = await _watching(tester, storedSeconds: 10);

    await _tickAt(tester, app, 20);

    expect(app.alert.warned, [_movie.jumpScares.single]);
  });
}
