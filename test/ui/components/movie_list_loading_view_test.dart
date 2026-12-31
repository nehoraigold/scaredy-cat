import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../loading_dots_finders.dart';
import 'component_harness.dart';

const _step = AppMotion.dotStep;

Future<void> _pumpView(WidgetTester tester) =>
    pumpComponent(tester, const MovieListLoadingView());

void main() {
  testWidgets('#326 AC-2: the first frame reads "Loading movies..."', (
    tester,
  ) async {
    await _pumpView(tester);

    expect(find.text('Loading movies...'), findsOneWidget);
    expect(visibleDots(tester), 3);
  });

  testWidgets('#326 AC-3: the dots step 3 → 0 → 1 → 2 → 3 → 0, once a '
      'second', (tester) async {
    await _pumpView(tester);

    await tester.pump(_step - const Duration(milliseconds: 1));
    expect(visibleDots(tester), 3, reason: 'no step at 999 ms');
    await tester.pump(const Duration(milliseconds: 1));
    expect(visibleDots(tester), 0, reason: 'a step at 1 s');
    for (final expected in [1, 2, 3, 0]) {
      await tester.pump(_step);
      expect(visibleDots(tester), expected);
    }
  });

  testWidgets('#326 AC-4: the text keeps its size at every step, and hidden '
      'dots keep their place', (tester) async {
    await _pumpView(tester);
    final size = tester.getSize(loadingMessage);

    for (var step = 0; step < 4; step++) {
      expect(tester.getSize(loadingMessage), size, reason: 'step $step');
      expect(loadingDots(tester), hasLength(3));
      expect(loadingDots(tester).map((dot) => dot.text), ['.', '.', '.']);
      await tester.pump(_step);
    }
  });

  testWidgets('#326 AC-7: screen readers hear "Loading movies" at every step, '
      'as one unchanging live region', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpView(tester);

    for (var step = 0; step < 4; step++) {
      expect(
        tester.getSemantics(loadingMessage),
        isSemantics(label: MovieListLoadingView.message, isLiveRegion: true),
        reason: 'step $step',
      );
      await tester.pump(_step);
    }
    semantics.dispose();
  });

  testWidgets('#326 AC-8: replacing the view disposes its ticker', (
    tester,
  ) async {
    await _pumpView(tester);
    expect(tester.binding.transientCallbackCount, greaterThan(0));

    await pumpComponent(tester, const SizedBox());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('#326 AC-9: in an offstage tab the dots don\'t step', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const TickerMode(enabled: false, child: MovieListLoadingView()),
    );

    await tester.pump(_step * 3);

    expect(visibleDots(tester), 3);
    expect(tester.binding.transientCallbackCount, 0);
  });
}
