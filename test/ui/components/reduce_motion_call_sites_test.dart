import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_title_block.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/components/status/status_message.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'component_harness.dart';
import 'switch_movie_sheet_harness.dart';

const _before = 'Before';
const _after = 'After';

/// Content swaps that the dock, the countdown, the save-error card and the
/// now-playing slot test in their own files.
final _swaps = <String, Widget Function(String text)>{
  'StatusCard': (text) =>
      StatusCard(message: StatusMessage(AppGlyph.bell, text), stateKey: text),
  'NowPlayingTitleBlock': (text) =>
      NowPlayingTitleBlock(label: text, title: 'Movie'),
};

void _reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

void main() {
  for (final MapEntry(key: name, value: build) in _swaps.entries) {
    testWidgets('AC-4: with reduce motion, $name swaps in one frame', (
      tester,
    ) async {
      _reduceMotion(tester);
      await pumpComponent(tester, build(_before));

      await pumpComponent(tester, build(_after));

      expect(find.text(_before), findsNothing);
      expect(find.text(_after), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('AC-5: $name fades the old content out over fade', (
      tester,
    ) async {
      await pumpComponent(tester, build(_before));

      await pumpComponent(tester, build(_after));
      await tester.pump();
      await tester.pump(AppMotion.fade ~/ 2);
      expect(find.text(_before), findsOneWidget);

      // An animation is done only once its time has passed its duration.
      await tester.pump(AppMotion.fade ~/ 2 + const Duration(milliseconds: 1));
      await tester.pump();
      expect(find.text(_before), findsNothing);
      expect(find.text(_after), findsOneWidget);
    });
  }

  testWidgets('AC-6: without reduce motion the sheet slides in', (
    tester,
  ) async {
    final heading = find.text(SwitchMovieSheet.heading);
    await SwitchMovieSheetHost().pump(tester);

    await tester.tap(find.text(openSheetLabel));
    await tester.pump();
    await tester.pump();
    final early = tester.getRect(heading);
    await tester.pumpAndSettle();

    expect(tester.getRect(heading).top, lessThan(early.top));
  });
}
