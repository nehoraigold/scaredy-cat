import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../fakes/pending_movie_reader.dart';
import '../fakes/reduce_motion_settings.dart';
import '../fakes/sample_movies.dart';
import 'app_harness.dart';
import 'find_back_button.dart';
import 'find_glyph.dart';
import 'main_screen_harness.dart';
import 'navigation/screen_slide_harness.dart';
import 'screens/ready_screen_harness.dart';
import 'screens/timer_phase_motion_harness.dart';

/// Expects nothing left animating after the trigger's frame.
void _expectCut(WidgetTester tester) =>
    expect(tester.hasRunningAnimations, isFalse);

void main() {
  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    group('AC-29 under $name:', () {
      testWidgets('a push and a pop are cuts', (tester) async {
        useReduceMotionSetting(tester, setting);
        await AppHarness([SampleMovies.haunting]).pump(tester);

        await tester.tap(find.byType(MovieRow));
        await tester.pump();
        final movie = find.byType(MovieScreen);
        expect(slideOpacity(tester, movie), 1);
        expect(slideOffset(tester, movie), 0);
        _expectCut(tester);

        await tester.tap(screenBackButton);
        await tester.pump();
        expect(movie, findsNothing);
        expect(find.byType(MoviesScreen), findsOneWidget);
        _expectCut(tester);
      });

      testWidgets('Start is a cut to the timer', (tester) async {
        useReduceMotionSetting(tester, setting);
        await openReady(tester);

        await tester.tap(startButton);
        await tester.pump();

        expect(find.byType(ReadyScreen), findsNothing);
        _expectCut(tester);
      });

      testWidgets('pause swaps the label and glyph as cuts', (tester) async {
        useReduceMotionSetting(tester, setting);
        await startTimer(tester);

        await tester.tap(pauseControl);
        await tester.pump();

        expect(pausedLabel, findsOneWidget);
        expect(nextLabel, findsNothing);
        expect(findGlyph(AppGlyph.play), findsOneWidget);
        // No _expectCut: the button's own ink splash is still running.
        expect(findGlyph(AppGlyph.pause), findsNothing);
      });

      testWidgets('loading to the list is a cut', (tester) async {
        useReduceMotionSetting(tester, setting);
        final reader = PendingMovieReader();
        await tester.pumpWidget(MainScreenHarness(reader));

        reader.complete(SampleMovies.two);
        await tester.pump();

        expect(find.byType(MoviesScreen), findsOneWidget);
        expect(find.byType(MovieListLoadingView), findsNothing);
        _expectCut(tester);
      });
    });
  }
}
