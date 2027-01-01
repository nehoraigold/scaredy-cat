import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_menu_button.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../timer_harness.dart';
import 'end_movie_harness.dart';

final _more = find.text(EndMovieMenuButton.moreLabel);
final _dots = find.byWidgetPredicate(
  (widget) => widget is GlyphIcon && widget.glyph == AppGlyph.more,
);
final _endLabel = find.descendant(
  of: endMenu,
  matching: find.text(EndMovieMenuButton.endLabel),
);

void main() {
  testWidgets('AC-1: playing or paused shows "…" and no End; finished shows '
      'neither and no slot', (tester) async {
    final app = await startWatching(tester, endMovie);
    for (final status in [PlaybackStatus.playing, PlaybackStatus.paused]) {
      expect(playbackOf(tester).status, status);
      expect(endMenu, findsOneWidget);
      expect(isMenuOpen(tester), isFalse);
      expect(find.text('End'), findsNothing);
      expect(_endLabel, findsNothing);
      if (status == PlaybackStatus.playing) await tapPlaybackControl(tester);
    }

    await tapPlaybackControl(tester);
    await tickTo(tester, app, endRuntime);

    expect(endMenu, findsNothing);
    expect(
      tester.widget<ScreenHeader>(find.byType(ScreenHeader)).trailing,
      null,
    );
  });

  testWidgets('AC-2: tapping "…" opens End movie, 124 × 48, with no dots', (
    tester,
  ) async {
    await startWatching(tester, endMovie);
    expect(_dots, findsOneWidget);

    await openEndMenu(tester);

    expect(isMenuOpen(tester), isTrue);
    expect(_endLabel, findsOneWidget);
    expect(_dots, findsNothing);
    expect(_more, findsNothing);
    expect(
      tester.getSize(endMenu),
      const Size(AppTimerLayout.endMovieMenuWidth, AppSizes.backButton),
    );
  });

  final outsideTaps = <String, Finder>{
    'pause': find.byType(PlaybackControl),
    'the back arrow': skipBack,
    'the forward arrow': skipForward,
    'the title': find.text(endMovie.title),
    'empty screen': find.byType(MovieScreen),
  };
  for (final MapEntry(key: name, value: target) in outsideTaps.entries) {
    testWidgets('AC-3: a tap on $name only closes the menu', (tester) async {
      final app = await startWatching(tester, endMovie);
      await tickTo(tester, app, seconds(40));
      await openEndMenu(tester);

      await tester.tap(target.first, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(isMenuOpen(tester), isFalse);
      expect(playbackOf(tester).status, PlaybackStatus.playing);
      expect(playbackOf(tester).elapsed, seconds(40));
      expect(app.tapFeedback.tapCount, 0);
      expect(endSheet, findsNothing);
    });
  }

  testWidgets('AC-4: Back closes an open menu, then leaves the timer', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);
    await openEndMenu(tester);

    await app.systemBack(tester);
    expect(isMenuOpen(tester), isFalse);
    expect(find.byType(MovieScreen), findsOneWidget);

    await app.systemBack(tester);
    expect(find.byType(MovieScreen), findsNothing);
    expect(selectionOf(tester).value, same(endMovie));
  });

  testWidgets('AC-4, E-12: with the menu closed one Back leaves', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);

    await app.systemBack(tester);

    expect(find.byType(MovieScreen), findsNothing);
    expect(find.byType(MoviesScreen), findsOneWidget);
  });

  testWidgets('AC-5: End movie opens the sheet with the menu open behind', (
    tester,
  ) async {
    await startWatching(tester, endMovie);

    await openEndSheet(tester);

    expect(endSheet, findsOneWidget);
    expect(isMenuOpen(tester), isTrue);
  });
}
