import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../screens/movie_timer_harness.dart';
import '../watch_movie.dart';

final _long = movieWithScaresAt(
  'The Texas Chainsaw Massacre: The Beginning of the End of Everything',
  [seconds(30)],
  runtime: const Duration(hours: 1, minutes: 31),
);

Future<AppHarness> _pumpAt2x(WidgetTester tester) async {
  useSurface(tester, phone);
  final app = AppHarness([_long]);
  await app.pump(tester);
  return app;
}

// Lives here for this folder's real fonts, whose widths are what can
// overflow: the placeholder font is wider still and hides nothing.
void main() {
  testWidgets('#245 AC-11: a long title at 2x on Movies does not overflow', (
    tester,
  ) async {
    await _pumpAt2x(tester);

    expect(tester.takeException(), isNull);
  });

  testWidgets('#245 AC-11: a long title at 2x on Movie does not overflow', (
    tester,
  ) async {
    final app = await _pumpAt2x(tester);
    await app.openMovie(tester, _long.title);

    expect(tester.takeException(), isNull);
  });

  testWidgets('#245 AC-11: a long title at 2x on Ready does not overflow', (
    tester,
  ) async {
    final app = await _pumpAt2x(tester);
    await app.openMovie(tester, _long.title);
    await tester.scrollUntilVisible(find.text(MovieScreen.watchLabel), 100);
    await openReadyScreen(tester);

    expect(tester.takeException(), isNull);
  });
}
