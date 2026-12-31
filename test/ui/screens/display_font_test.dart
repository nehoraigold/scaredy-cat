import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_summary.dart';
import 'package:scaredy_cat/ui/components/screen_parts/app_header.dart';
import 'package:scaredy_cat/ui/components/timer/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../watch_movie.dart';

final _movie = SampleMovies.haunting;
const _display = AppTypography.displayFamily;

String? _family(WidgetTester tester, Finder text) =>
    tester.renderObject<RenderParagraph>(text).text.style?.fontFamily;

Finder _in(Type parent, Finder child) =>
    find.descendant(of: find.byType(parent), matching: child);

Future<AppHarness> _openMovie(WidgetTester tester) async {
  final app = AppHarness(SampleMovies.two);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  return app;
}

void main() {
  testWidgets('#199 AC-17: the app name is in the display font', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    expect(_family(tester, _in(AppHeader, find.byType(RichText))), _display);
  });

  testWidgets('#199 AC-17: Movie title, heading and stats are display, '
      'the hint and the button label are not', (tester) async {
    await _openMovie(tester);

    expect(
      _family(tester, _in(MovieScreen, find.text(_movie.title))),
      _display,
    );
    expect(_family(tester, find.text(MovieScreen.jumpScaresHeading)), _display);
    expect(_family(tester, _in(ScareSummary, find.text('1')).first), _display);
    expect(_family(tester, find.text(MovieScreen.watchHint)), isNot(_display));
    expect(_family(tester, find.text(MovieScreen.watchLabel)), isNot(_display));
  });

  testWidgets('#199 AC-17: the Ready title is display, the body is not', (
    tester,
  ) async {
    await _openMovie(tester);
    await openReadyScreen(tester);

    expect(
      _family(tester, _in(ReadyScreen, find.text(_movie.title))),
      _display,
    );
    expect(
      _family(tester, find.text(ReadyScreen.instruction)),
      isNot(_display),
    );
  });

  testWidgets('#199 AC-17: the timer countdown is display, the label and '
      'elapsed line are not', (tester) async {
    await _openMovie(tester);
    await watchMovie(tester);

    final countdown = _in(
      ScareCountdownHero,
      find.textContaining(RegExp(r'^\d\d:\d\d$')),
    );
    expect(_family(tester, countdown), _display);
    final elapsed = _in(ScareCountdownHero, find.textContaining('Elapsed'));
    expect(_family(tester, elapsed), isNot(_display));
  });
}
