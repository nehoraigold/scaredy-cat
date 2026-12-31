import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../fake_system_insets.dart';
import '../watch_movie.dart';
import 'golden_scare_description.dart';

/// The mockups' phone size. Golden tests render as Android, because they
/// load no iOS system font, so a 26 dp system inset stands in for an
/// iPhone's 34 dp home indicator: the bars sit 26 above the edge on both.
const mockupPhone = Size(390, 844);
const _bottomInset = 26.0;
const _statusBar = 47.0;

/// The mockups' list: title, year and scare count, in its order.
const _rows = [
  ('Alien', '1979', 11),
  ('The Babadook', '2014', 11),
  ('The Conjuring', '2013', 12),
  ('The Descent', '2005', 16),
  ('Get Out', '2017', 10),
  ('Halloween', '1978', 13),
  ('Hereditary', '2018', 8),
  ('Insidious', '2010', 24),
  ('It Follows', '2014', 5),
  ('Jaws', '1975', 4),
  ('A Quiet Place', '2018', 14),
  ('The Shining', '1980', 3),
];

/// The playing movie's runtime, and where it is: 42 s before a scare, with
/// the ring at the mockup's 30.6 of 94.25 (stroke-dasharray).
const _runtime = Duration(minutes: 100);
const _elapsed = Duration(seconds: 1948);
const _nextScare = Duration(seconds: 1990);

/// Hereditary as the Movie mockup draws it: its details and its 8 minor
/// scares at the mockup's times.
final Movie mockupHereditary = buildMovie(
  title: 'Hereditary',
  year: '2018',
  runtime: const Duration(hours: 2, minutes: 7),
  director: 'Ari Aster',
  jumpScares: [
    for (final (h, m, s) in const [
      (0, 14, 29),
      (0, 37, 50),
      (1, 8, 50),
      (1, 18, 19),
      (1, 18, 29),
      (1, 27, 58),
      (1, 49, 47),
      (1, 53, 22),
    ])
      scareAt(
        Duration(hours: h, minutes: m, seconds: s),
        description: goldenScareDescription,
      ),
  ],
);

Movie _movie((String, String, int) row) {
  final (title, year, count) = row;
  if (title == mockupHereditary.title) return mockupHereditary;
  final first = title == 'The Conjuring' ? _nextScare : seconds(60);
  return buildMovie(
    title: title,
    year: year,
    runtime: _runtime,
    jumpScares: <JumpScare>[
      for (var i = 0; i < count; i++) scareAt(first + seconds(60 * i)),
    ],
  );
}

/// Pumps the app at [mockupPhone] size with the mockups' insets, and the
/// mockups' movies unless [movies] is given.
Future<AppHarness> pumpMockupPhone(
  WidgetTester tester, {
  List<Movie>? movies,
  BuildInfo buildInfo = BuildInfo.unknown,
  SettingsMenu settingsMenu = SettingsMenu.empty,
}) async {
  fakeSystemInsets(tester, top: _statusBar, homeIndicator: _bottomInset);
  final app = AppHarness(movies ?? [for (final row in _rows) _movie(row)])
    ..buildInfo = buildInfo
    ..settingsMenu = settingsMenu;
  await app.pump(tester);
  await tester.pumpAndSettle();
  return app;
}

/// Plays The Conjuring up to 42 s before its next scare, then goes back to
/// Movies, where the mockups' now-playing bar shows it.
Future<void> playConjuringThenLeave(WidgetTester tester, AppHarness app) async {
  await app.openMovie(tester, 'The Conjuring');
  await watchMovie(tester);
  app.clock.tickAt(_elapsed);
  await tester.pump();
  await app.systemBack(tester);
  await tester.pumpAndSettle();
}
