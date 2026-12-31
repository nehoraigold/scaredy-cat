import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/components/timer/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/timer/timer_scare_type.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_dial.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../settings/display_motion_harness.dart' show shippedMenu;
import '../settings/general_harness.dart';
import '../watch_movie.dart';

const doorSlams = 'Door slams';
const ghostInMirror = 'Ghost in mirror';
const somethingMoves = 'Something moves';

/// Six lines on every surface, whatever its width.
const sixLines = 'one\ntwo\nthree\nfour\nfive\nsix';

/// 3:00 long: a minor scare at 0:30, a major one at 1:00 and an unknown one
/// at 1:30. The first scare's description can be changed.
Movie threeScares({String first = doorSlams}) => movieOfScares([
  (30, first, JumpScareType.minor),
  (60, ghostInMirror, JumpScareType.major),
  (90, somethingMoves, JumpScareType.unknown),
]);

/// Two lines in the wide test font, on every surface.
const twoLines = 'Door slams\nupstairs';

/// A 3:00 long movie with a scare at each second, described and typed. Its
/// title is short, so it stays on one line in the wide test font.
Movie movieOfScares(
  List<(int, String, JumpScareType)> scares, {
  String title = 'Boo',
}) => buildMovie(
  title: title,
  runtime: seconds(180),
  jumpScares: [
    for (final (second, description, type) in scares)
      JumpScare(time: seconds(second), description: description, type: type),
  ],
);

/// Starts [movie]'s timer in [app], or in a new one with the shipped
/// settings, and moves it to [second].
Future<AppHarness> startTimerAt(
  WidgetTester tester,
  int second, {
  Movie? movie,
  bool spoilerFree = false,
  bool majorOnly = false,
}) async {
  final shown = movie ?? threeScares();
  final app = AppHarness([shown])..settingsMenu = shippedMenu;
  await storeSpoilerFree(app, value: spoilerFree);
  if (majorOnly) {
    await app.preferenceStore.writeBool(ScareFilterPreference.key, value: true);
  }
  await app.pump(tester);
  await app.openMovie(tester, shown.title);
  await watchMovie(tester);
  await tickToSecond(tester, app, second);
  return app;
}

Future<void> tickToSecond(
  WidgetTester tester,
  AppHarness app,
  int second,
) async {
  app.clock.tickAt(seconds(second));
  await tester.pumpAndSettle();
}

/// Every icon on the dial while the movie isn't finished: the next scare's
/// type, wherever it is.
final typeIcon = find.descendant(
  of: find.byType(MovieTimerDial),
  matching: find.byType(GlyphIcon),
);

List<String?> _textsIn(WidgetTester tester, Type part) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(of: find.byType(part), matching: find.byType(Text)),
  ))
    text.data,
];

/// Checks that exactly the given parts show: inside the ring the icon of type
/// [icon] in its own color with its word, and under it [description]. Null
/// means that part isn't built at all.
void expectDetails(
  WidgetTester tester, {
  required JumpScareType? icon,
  required String? description,
}) {
  final icons = tester.widgetList<GlyphIcon>(typeIcon);
  expect(
    [for (final drawn in icons) (drawn.glyph, drawn.color)],
    [
      if (icon != null)
        (
          JumpScareTypeStyle.of(icon).glyph,
          JumpScareTypeStyle.of(icon)
              .color(Theme.of(tester.element(typeIcon)).colorScheme),
        ),
    ],
  );
  expect(_textsIn(tester, TimerScareType), [
    if (icon != null) JumpScareTypeStyle.of(icon).label,
  ]);
  expect(_textsIn(tester, NextScareDetails), [?description]);
  expect(
    find.byType(NextScareDetails),
    description == null ? findsNothing : findsOneWidget,
  );
}

/// Checks that nothing shows about a next scare, in the ring or under it.
void expectNoDetails(WidgetTester tester) =>
    expectDetails(tester, icon: null, description: null);
