import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';

import '../pull_to_refresh_driver.dart';
import '../refresh_notice_driver.dart';
import 'golden_frame.dart';
import 'golden_test_case.dart';

const _textScales = {'1x': 1.0, '2x': 2.0};

void _useTextScale(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _launch(WidgetTester tester) async {
  await PullToRefreshDriver.backendApp().pump(tester);
  await tester.pumpAndSettle();
}

void main() {
  for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
    testGolden(
      'AC-47: Movies pulled past the trigger at text scale $scaleName',
      goldenFile: 'goldens/movies_pull_armed_$scaleName.png',
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await _launch(tester);
        await PullToRefreshDriver.pull(tester);
        await tester.pump();
      },
    );

    testGolden(
      'AC-47: Movies refreshing, the arrow a quarter turn in, at text scale '
      '$scaleName',
      goldenFile: 'goldens/movies_pull_refreshing_$scaleName.png',
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await _launch(tester);
        await PullToRefreshDriver.pullAndRelease(tester);
        await tester.pump(const Duration(milliseconds: 250));
      },
    );

    testGolden(
      'AC-48: a short refresh notice over Movies at text scale $scaleName',
      goldenFile: 'goldens/movies_notice_short_$scaleName.png',
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await RefreshNoticeDriver.launchFailing(tester);
        await tester.pump(const Duration(seconds: 1));
      },
    );

    testGolden(
      'AC-48: a long refresh notice over Movies at text scale $scaleName',
      goldenFile: 'goldens/movies_notice_long_$scaleName.png',
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        final app = PullToRefreshDriver.backendApp(
          savedAge: const Duration(days: 400),
        )..reader.failNext(const MovieServerFailure(503));
        await app.pump(tester);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      },
    );
  }

  testGolden(
    'AC-49: the refresh glyph, its arrowhead at the top pointing right',
    goldenFile: 'goldens/glyph_refresh.png',
    subject: find.byType(GlyphIcon),
    pumpState: (tester) async {
      await tester.pumpWidget(
        GoldenFrame(
          Builder(
            builder: (context) => Center(
              child: GlyphIcon(
                AppGlyph.refresh,
                color: Theme.of(context).colorScheme.secondary,
                size: const Size.square(96),
              ),
            ),
          ),
        ),
      );
    },
  );
}
