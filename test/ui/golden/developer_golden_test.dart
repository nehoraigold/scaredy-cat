import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie_data_source.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';

import '../settings/developer_harness.dart';
import 'golden_test_case.dart';

const _textScales = {'1x': 1.0, '2x': 2.0};

void _useTextScale(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
    testGolden(
      'AC-26: the dev Settings menu with the wrench at text scale $scaleName',
      goldenFile: 'goldens/developer_menu_$scaleName.png',
      subject: find.byType(SettingsScreen),
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await pumpDevSettings(tester);
      },
    );

    testGolden(
      'AC-26: Developer with bundled data at text scale $scaleName',
      goldenFile: 'goldens/developer_area_bundled_$scaleName.png',
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await pumpDeveloperArea(tester);
      },
    );
  }

  testGolden(
    'AC-26: Developer with a long backend host at text scale 2x',
    goldenFile: 'goldens/developer_area_backend_2x.png',
    pumpState: (tester) async {
      _useTextScale(tester, 2);
      await pumpDeveloperArea(
        tester,
        dataSource: const MovieDataSource.backend(
          'scaredy-cat-backend.eu-west-1.example.com',
        ),
      );
    },
  );
}
