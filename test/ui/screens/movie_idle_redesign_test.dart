import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/jump_scares/no_jump_scares_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_summary.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/components/scrolling/bottom_fade.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../fake_system_insets.dart';
import '../navigation/now_playing_harness.dart';

const _systemInset = 26.0;

final _withScares = movieWithScaresAt('Scary', [seconds(10), seconds(20)]);
final _noScares = buildMovie(title: 'Calm');

Future<void> _open(WidgetTester tester, Movie movie) async {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = AppHarness([movie]);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
}

double _top(WidgetTester tester, Finder finder) =>
    tester.getTopLeft(finder.first).dy;

double _bottomGap(WidgetTester tester, Finder finder) =>
    tester.view.physicalSize.height / tester.view.devicePixelRatio -
    tester.getBottomLeft(finder).dy;

void main() {
  testWidgets('AC-20: header, stats, Watch Movie, hint, heading, then the '
      'scare rows, with each type counted', (tester) async {
    await _open(tester, _withScares);

    final order = [
      find.byType(ScreenHeader),
      find.byType(ScareSummary),
      find.byType(PrimaryActionButton),
      find.text(MovieScreen.watchHint),
      find.byType(SectionHeading),
      find.byType(JumpScareTile),
    ].map((finder) => _top(tester, finder)).toList();
    expect(order, [...order]..sort());
    expect(
      find.descendant(of: find.byType(ScareSummary), matching: find.text('2')),
      findsNWidgets(2),
    );
  });

  testWidgets('AC-21, #307: with no scares, the no-scares card follows the '
      'header after 22 dp, and there is no stats card, Watch Movie, heading '
      'or scare card', (tester) async {
    await _open(tester, _noScares);

    expect(find.byType(ScareSummary), findsNothing);
    expect(find.byType(PrimaryActionButton), findsNothing);
    expect(find.byType(SectionHeading), findsNothing);
    expect(find.byType(DividedCard), findsNothing);
    expect(
      _top(tester, find.byType(NoJumpScaresCard)) -
          tester.getBottomLeft(find.byType(ScreenHeader)).dy,
      22,
    );
  });

  testWidgets('AC-26: a double tap on Watch Movie leaves one running timer', (
    tester,
  ) async {
    await _open(tester, _withScares);

    await tester.tap(find.byType(PrimaryActionButton));
    await tester.tap(find.byType(PrimaryActionButton), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(MovieTimerLayout), findsOneWidget);
    expect(playbackOf(tester).isPlaying, isTrue);
  });

  testWidgets('AC-25: on Movie the now-playing bar sits where the tab bar '
      'does on the tabs, over the bottom fade, and the scroll ends above '
      'it', (tester) async {
    tester.view.devicePixelRatio = 1;
    fakeSystemInsets(tester, homeIndicator: _systemInset);
    addTearDown(tester.view.reset);
    final app = await playThenLeave(tester);
    await tester.pumpAndSettle();
    final tabBarGap = _bottomGap(tester, find.byType(GlassTabBar));

    await app.openMovie(tester, otherMovie.title);
    final bar = find.descendant(
      of: nowPlayingBar,
      matching: find.byType(GlassSurface),
    );
    expect(_bottomGap(tester, bar), tabBarGap);
    expect(tabBarGap, _systemInset);
    expect(
      find.descendant(
        of: find.byType(MovieScreen),
        matching: find.byType(BottomFade),
      ),
      findsOneWidget,
    );

    await tester.drag(find.byType(Scrollable).last, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.byType(JumpScareTile).last).dy,
      lessThanOrEqualTo(tester.getTopLeft(bar).dy),
    );
  });
}
