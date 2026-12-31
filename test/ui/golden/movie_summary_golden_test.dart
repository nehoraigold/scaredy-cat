import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

import '../../fakes/movie_builder.dart';
import '../screens/movie_page_harness.dart';
import '../screens/movie_summary_harness.dart';
import '../screens/scare_reveal_harness.dart' show usePhone;
import 'golden_test_case.dart';

const _premise =
    'A family takes over a remote house for the winter, and their youngest '
    'starts talking to someone nobody else can see.';

const _long =
    'A family takes over a remote house for the winter, hoping for a fresh '
    'start far from the city. Their youngest starts talking to someone nobody '
    'else can see, and the locals won’t say who lived there before. As the '
    'snow closes the only road, they look for answers in the cellar, the '
    'attic and an old photo album that seems to know them.';

/// Tall enough for the whole page at 2x text.
const _tallPhone = Size(360, 1400);

Movie _movie({String description = _premise, bool hasScares = true}) =>
    buildMovie(
      title: 'The Haunting',
      year: '1999',
      runtime: const Duration(minutes: 90),
      director: 'Jane Doe',
      description: description,
      jumpScares: [
        if (hasScares) ...const [
          JumpScare(
            time: Duration(minutes: 12),
            description: 'A door slams',
            type: JumpScareType.major,
          ),
          JumpScare(
            time: Duration(minutes: 40),
            description: 'A face in the mirror',
            type: JumpScareType.minor,
          ),
        ],
      ],
    );

/// Opens the long text's page with spoiler-free on, then Summary, scrolled to
/// [fraction] of the way through.
Future<void> _openLongText(WidgetTester tester, double fraction) async {
  await openMoviePage(tester, _movie(description: _long), spoilerFree: true);
  await tapSummary(tester);
  final position = summaryPosition(tester);
  position.jumpTo((position.maxScrollExtent * fraction).roundToDouble());
  await tester.pumpAndSettle();
}

void main() {
  for (final (id, name, spoilerFree) in [
    ('AC-33', 'off', false),
    ('AC-34', 'on', true),
  ]) {
    testGolden(
      '#365 $id: Summary as the page opens, spoiler-free $name',
      goldenFile: 'goldens/movie_summary_spoiler_free_$name.png',
      pumpState: (tester) =>
          openMoviePage(tester, _movie(), spoilerFree: spoilerFree),
    );
  }

  testGolden(
    '#365 AC-35: Summary opened, spoiler-free on',
    goldenFile: 'goldens/movie_summary_opened.png',
    pumpState: (tester) async {
      await openMoviePage(tester, _movie(), spoilerFree: true);
      await tapSummary(tester);
    },
  );

  for (final (id, name, fraction) in [
    ('AC-36', 'top', 0.0),
    ('AC-37', 'middle', 0.5),
    ('AC-38', 'end', 1.0),
  ]) {
    testGolden(
      '#365 $id: long text in Summary, scrolled to its $name',
      goldenFile: 'goldens/movie_summary_long_$name.png',
      pumpState: (tester) => _openLongText(tester, fraction),
    );
  }

  testGolden(
    '#365 AC-39: Summary for a movie with no jump scares',
    goldenFile: 'goldens/movie_summary_no_scares.png',
    pumpState: (tester) =>
        openMoviePage(tester, _movie(hasScares: false), spoilerFree: false),
  );

  testGolden(
    '#365 AC-40: Summary opened at 2x text',
    goldenFile: 'goldens/movie_summary_2x_text.png',
    surface: _tallPhone,
    pumpState: (tester) async {
      usePhone(tester, _tallPhone, textScale: 2);
      await openMoviePage(tester, _movie(), spoilerFree: false);
      await tapSummary(tester);
    },
  );
}
