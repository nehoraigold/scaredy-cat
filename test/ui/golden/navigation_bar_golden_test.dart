import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destinations.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import 'golden_test_case.dart';

const _textScales = {'1x': 1.0, '2x': 2.0};

void main() {
  for (final (index, destination) in appDestinations.indexed) {
    for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
      final tab = destination.label.toLowerCase();
      testGolden(
        'AC-21: the nav bar with $tab selected at text scale $scaleName',
        goldenFile: 'goldens/navigation_bar_${tab}_selected_$scaleName.png',
        pumpState: (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await AppHarness(SampleMovies.two).pump(tester);
          if (index > 0) {
            await tester.tap(find.text(destination.label));
          }
          await tester.pumpAndSettle();
        },
      );
    }
  }
}
