import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/scare_filter_preference.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/components/next_scare_details.dart';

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

/// A 3:00 long movie with a scare at each second, described and typed. Its
/// title is short, so it stays on one line in the wide test font.
Movie movieOfScares(List<(int, String, JumpScareType)> scares) => buildMovie(
  title: 'Boo',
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

/// [matching] under the timer ring.
Finder inDetails(Finder matching) =>
    find.descendant(of: find.byType(NextScareDetails), matching: matching);

final detailsIcon = inDetails(find.byType(GlyphIcon));

/// Checks that exactly the given parts are under the ring: the icon of type
/// [icon] in its own color with its word, and [description]. Null means that
/// part isn't built at all.
void expectDetails(
  WidgetTester tester, {
  required JumpScareType? icon,
  required String? description,
}) {
  final icons = tester.widgetList<GlyphIcon>(detailsIcon);
  expect(
    [for (final drawn in icons) (drawn.glyph, drawn.color)],
    [
      if (icon != null)
        (
          JumpScareTypeStyle.of(icon).glyph,
          JumpScareTypeStyle.of(icon)
              .color(Theme.of(tester.element(detailsIcon)).colorScheme),
        ),
    ],
  );
  final texts = tester.widgetList<Text>(inDetails(find.byType(Text)));
  expect(
    [for (final text in texts) text.data],
    [if (icon != null) JumpScareTypeStyle.of(icon).label, ?description],
  );
}
