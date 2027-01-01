import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/movie_details.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../find_back_button.dart';
import '../large_text_phone.dart';
import 'movie_timer_harness.dart';

const _runtime = Duration(hours: 2, minutes: 7);

final _movie = buildMovie(
  title: 'Hereditary',
  year: '2018',
  runtime: _runtime,
  director: 'Ari Aster',
  jumpScares: movieWithScaresAt('x', [seconds(30)]).jumpScares,
);

ScreenHeader _header(WidgetTester tester) =>
    tester.widget<ScreenHeader>(find.byType(ScreenHeader));

void main() {
  testWidgets('#217: the idle Movie screen starts with ScreenHeader holding '
      'the title and details', (tester) async {
    final app = AppHarness([_movie]);
    await app.pump(tester);
    await app.openMovie(tester, _movie.title);

    expect(find.byType(ScreenHeader), findsOneWidget);
    expect(_header(tester).title, _movie.title);
    expect(_header(tester).maxLines, isNull);
    expect(
      find.descendant(
        of: find.byType(ScreenHeader),
        matching: find.byType(MovieDetails),
      ),
      findsOneWidget,
    );
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('#217 AC-12: the timer starts with ScreenHeader, title only, '
      'at most 2 lines', (tester) async {
    await startTimer(tester, _movie, elapsed: seconds(5));

    expect(
      find.descendant(
        of: find.byType(MovieTimerLayout),
        matching: find.byType(ScreenHeader),
      ),
      findsOneWidget,
    );
    expect(_header(tester).title, _movie.title);
    expect(_header(tester).details, isEmpty);
    expect(_header(tester).maxLines, 2);
    expect(find.byType(MovieDetails), findsNothing);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('#217 AC-12: at large text the timer title still has at most '
      '2 lines', (tester) async {
    useLargeTextOnPhone(tester);
    await startTimer(tester, _movie, elapsed: seconds(5));

    expect(_header(tester).maxLines, 2);
  });

  testWidgets('#217 AC-12: the timer back button returns to the list and '
      'keeps the timer', (tester) async {
    final app = await startTimer(tester, _movie, elapsed: seconds(5));

    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();

    expect(find.byType(MovieTimerLayout), findsNothing);
    expect(app.clock.isRunning, isTrue);
  });
}
