import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../components/skip_button_finders.dart';
import '../fake_system_insets.dart';
import 'compact_timer_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';

const _smallPhone = Size(320, 568);
const _statusBar = 24.0;

/// The small phone below its status bar.
final _safeArea = Rect.fromLTRB(
  0,
  _statusBar,
  _smallPhone.width,
  _smallPhone.height,
);

Future<AppHarness> _startOnSmallPhone(
  WidgetTester tester, {
  Duration position = const Duration(seconds: 90),
  Movie? movie,
  double textScale = 1,
}) async {
  final app = await startSkippingAt(tester, position, movie: movie);
  fakeSystemInsets(tester, top: _statusBar);
  await showOn(tester, _smallPhone, textScale: textScale);
  return app;
}

void main() {
  for (final textScale in [1.0, 2.0]) {
    testWidgets('#517 AC-12: at ${textScale}x every compact option shows in '
        'order, inside the safe area and big enough', (tester) async {
      await _startOnSmallPhone(tester, textScale: textScale);

      for (final (_, arrow) in skipArrows) {
        await holdArrow(tester, arrow);
        final options = [
          for (final step in [30, 15, 5]) tester.getRect(stepOption(step)),
        ];

        for (final option in options) {
          expect(_safeArea.expandToInclude(option), _safeArea);
          expect(
            option.shortestSide,
            greaterThanOrEqualTo(kMinInteractiveDimension),
          );
        }
        expect(options[0].bottom, lessThanOrEqualTo(options[1].top));
        expect(options[1].bottom, lessThanOrEqualTo(options[2].top));
        await tester.tap(stepOption(5));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }

  for (final (index, (name, arrow)) in skipArrows.indexed) {
    testWidgets('#517 AC-13: a tap near the edge of a compact $name option '
        'picks it, or only closes the picker if it is the current one', (
      tester,
    ) async {
      final app = await _startOnSmallPhone(tester);

      for (final step in [30, 15, 5]) {
        for (final fromCenter in [-20.0, 20.0]) {
          await holdArrow(tester, arrow);
          await tester.tapAt(
            tester.getCenter(stepOption(step)) + Offset(0, fromCenter),
          );
          await tester.pumpAndSettle();

          expect(stepPicker, findsNothing);
          expect(skipNumbers(tester), ['5', '5']..[index] = '$step');
        }
      }
      expect(app.clock.elapsed, seconds(90));
    });
  }

  for (final (index, name, position, movie) in [
    (0, 'back at 0:00', Duration.zero, withRuntime),
    (1, 'forward at the last scare', seconds(120), noRuntime),
  ]) {
    testWidgets('#517 AC-18: $name, disabled, still opens its compact picker '
        'and a pick works', (tester) async {
      await _startOnSmallPhone(tester, position: position, movie: movie);
      final (_, arrow) = skipArrows[index];
      expect(isSkipEnabled(tester, arrow), isFalse);
      expect(
        find.text(PlaybackPhaseLabel.noMore),
        movie == noRuntime ? findsOneWidget : findsNothing,
      );

      await holdArrow(tester, arrow);
      expect(tester.getSize(stepPicker), compactPicker);
      await tester.tap(stepOption(15));
      await tester.pumpAndSettle();

      expect(stepPicker, findsNothing);
      expect(skipNumbers(tester), ['5', '5']..[index] = '15');
    });
  }
}
