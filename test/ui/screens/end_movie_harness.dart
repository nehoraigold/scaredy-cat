import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/ui/components/end_movie_button.dart';
import 'package:scaredy_cat/ui/components/end_movie_sheet.dart';
import 'package:scaredy_cat/ui/components/now_playing_bar.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';

import '../../fakes/scare_at.dart';

final endRuntime = seconds(180);
final endMovie = movieWithScaresAt('Two Scares', [
  seconds(60),
  seconds(120),
], runtime: endRuntime);

final endButton = find.byType(EndMovieButton);
final endSheet = find.byType(EndMovieSheet);
final confirmEnd = find.text(EndMovieSheet.endLabel);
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

/// Taps End and waits for the sheet.
Future<void> openEndSheet(WidgetTester tester) async {
  await tester.tap(endButton);
  await tester.pumpAndSettle();
}
