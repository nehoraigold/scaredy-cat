import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_menu_button.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_sheet.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';

import '../../fakes/scare_at.dart';

final endRuntime = seconds(180);
final endMovie = movieWithScaresAt('Two Scares', [
  seconds(60),
  seconds(120),
], runtime: endRuntime);

final endMenu = find.byType(EndMovieMenuButton);
final endSheet = find.byType(EndMovieSheet);
// The open menu behind the sheet reads "End movie" too.
final confirmEnd = find.descendant(
  of: endSheet,
  matching: find.text(EndMovieSheet.endLabel),
);
final keepWatching = find.text(EndMovieSheet.keepLabel);
final nowPlayingBars = find.byType(NowPlayingBar);
final backToMovies = find.widgetWithText(
  PrimaryActionButton,
  MovieTimerLayout.backToMoviesLabel,
);

MovieSelection selectionOf(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<MovieSelection>();

PlaybackController playbackOf(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<PlaybackController>();

/// Whether the "…" menu is open into its End movie capsule.
bool isMenuOpen(WidgetTester tester) =>
    tester.widget<EndMovieMenuButton>(endMenu).isOpen;

/// Taps "…" and waits for the End movie capsule.
Future<void> openEndMenu(WidgetTester tester) async {
  await tester.tap(endMenu);
  await tester.pumpAndSettle();
}

/// Opens the menu, taps End movie and waits for the sheet.
Future<void> openEndSheet(WidgetTester tester) async {
  await openEndMenu(tester);
  await tester.tap(endMenu);
  await tester.pumpAndSettle();
}
