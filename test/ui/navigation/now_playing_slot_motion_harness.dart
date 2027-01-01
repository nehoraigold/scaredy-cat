import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/ui/components/motion/fade_rise_transition.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/now_playing_slot.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import 'now_playing_harness.dart';

final halfFade = AppMotion.fade ~/ 2;

final barSemantics = find.semantics.byLabel(RegExp('^Now playing:'));

/// The first bar in the tree, which is the leaving one while two show.
final firstBar = nowPlayingBar.first;

double slotHeight(WidgetTester tester) =>
    tester.getSize(find.byType(NowPlayingSlot).first).height;

double barTop(WidgetTester tester, [Finder? bar]) =>
    tester.getTopLeft(bar ?? firstBar).dy;

double barOpacity(WidgetTester tester, [Finder? bar]) => tester
    .widget<Opacity>(
      find.ancestor(of: bar ?? firstBar, matching: find.byType(Opacity)).first,
    )
    .opacity;

Animation<double> barAnimation(WidgetTester tester, [Finder? bar]) => tester
    .widget<FadeRiseTransition>(
      // The nearest, because a Movie screen fades as a whole too.
      find
          .ancestor(
            of: bar ?? firstBar,
            matching: find.byType(FadeRiseTransition),
          )
          .first,
    )
    .animation;

void reduceMotion(WidgetTester tester) => useReduceMotionSetting(
  tester,
  const FakeAccessibilityFeatures(disableAnimations: true),
);

MovieSelection _selectionOf(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<MovieSelection>();

/// Finishes the movie and ends the session, so the bar starts leaving. Pumps
/// one frame only.
Future<void> endSession(WidgetTester tester, AppHarness app) async {
  app.clock.tickAt(seconds(5000));
  await tester.pumpAndSettle();
  _selectionOf(tester).clear();
  await tester.pump();
}

/// Starts the selected movie again, choosing [nowPlayingMovie] first if the
/// session ended, so the bar starts entering.
Future<void> startSession(WidgetTester tester) async {
  final selection = _selectionOf(tester);
  if (selection.value == null) selection.select(nowPlayingMovie);
  playbackOf(tester).start();
  await tester.pump();
}

/// Selects [otherMovie], which resets playback so the bar starts leaving,
/// then a frame later starts it, so its bar enters.
Future<void> switchToOther(WidgetTester tester) async {
  _selectionOf(tester).select(otherMovie);
  await tester.pump();
  await startSession(tester);
}
