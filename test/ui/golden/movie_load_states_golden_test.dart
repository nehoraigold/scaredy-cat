import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import 'golden_frame.dart';
import 'golden_test_case.dart';

const _textScales = {'1x': 1.0, '2x': 2.0};

final _errors = <String, Widget>{
  'error_network': MovieLoadErrorView(
    const MovieNetworkFailure(),
    onRetry: () {},
  ),
  'error_server': MovieLoadErrorView(
    const MovieServerFailure(503),
    onRetry: () {},
  ),
  'error_data': MovieLoadErrorView(const MovieDataFailure(), onRetry: () {}),
};

const _criteria = {
  'error_network': 'AC-18',
  'error_server': 'AC-19',
  'error_data': 'AC-20',
};

/// The loading view after [steps] dot steps, so each step gets a golden.
/// It never settles while the dots tick, so this pumps fixed times instead.
Future<void> _pumpLoading(WidgetTester tester, double scale, int steps) async {
  await tester.pumpWidget(
    GoldenFrame(const MovieListLoadingView(), textScale: scale),
  );
  await tester.pump(AppMotion.dotStep * steps);
}

void main() {
  for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
    testGolden(
      'AC-17 (#107), #326 AC-10: loading at text scale $scaleName',
      goldenFile: 'goldens/loading_$scaleName.png',
      pumpState: (tester) => _pumpLoading(tester, scale, 0),
    );
    for (final (name, state) in _errors.entries.map((e) => (e.key, e.value))) {
      testGolden(
        '${_criteria[name]} (#107): $name at text scale $scaleName',
        goldenFile: 'goldens/${name}_$scaleName.png',
        pumpState: (tester) async {
          await tester.pumpWidget(GoldenFrame(state, textScale: scale));
          await tester.pumpAndSettle();
        },
      );
    }
  }

  for (final (steps, dots) in [(1, 0), (2, 1), (3, 2)]) {
    testGolden(
      '#326 AC-10: loading with $dots dots',
      goldenFile: 'goldens/loading_dots_$dots.png',
      pumpState: (tester) => _pumpLoading(tester, 1, steps),
    );
  }

  testGolden(
    '#326 AC-10: loading under reduce motion holds three dots',
    goldenFile: 'goldens/loading_reduce_motion.png',
    pumpState: (tester) async {
      useReduceMotionSetting(tester, reduceMotionSettings.values.first);
      await _pumpLoading(tester, 1, 2);
    },
  );
}
