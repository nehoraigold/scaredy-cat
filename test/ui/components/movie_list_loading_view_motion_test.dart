import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../loading_dots_finders.dart';
import 'component_harness.dart';

const _step = AppMotion.dotStep;

Future<void> _pumpView(WidgetTester tester) =>
    pumpComponent(tester, const MovieListLoadingView());

void main() {
  reduceMotionSettings.forEach((name, setting) {
    testWidgets('#326 AC-5: under $name three dots hold and nothing ticks', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      await _pumpView(tester);

      await tester.pump(_step * 5);

      expect(visibleDots(tester), 3);
      expect(tester.binding.transientCallbackCount, 0);
    });
  });

  testWidgets('#326 AC-6: turning reduce motion on mid-cycle holds three '
      'dots; turning it off starts the cycle again', (tester) async {
    await _pumpView(tester);
    await tester.pump(_step * 2);
    expect(visibleDots(tester), 1);

    useReduceMotionSetting(tester, reduceMotionSettings.values.first);
    await tester.pump();
    expect(visibleDots(tester), 3);
    await tester.pump(_step * 2);
    expect(visibleDots(tester), 3);
    expect(tester.binding.transientCallbackCount, 0);

    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pump();
    expect(visibleDots(tester), 3);
    await tester.pump(_step);
    expect(visibleDots(tester), 0);
  });
}
