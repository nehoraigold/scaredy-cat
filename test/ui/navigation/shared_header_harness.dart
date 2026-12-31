import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/glass/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/text/whole_word_text.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';

/// A movie with enough scares that its Movie screen scrolls.
final sharedMovie = buildMovie(
  title: 'The Haunting',
  year: '1999',
  jumpScares: [
    for (var minute = 1; minute <= 12; minute++)
      JumpScare(
        time: Duration(minutes: minute),
        description: 'Scare $minute',
        type: JumpScareType.minor,
      ),
  ],
);

final otherMovie = buildMovie(
  title: 'Quiet Film',
  jumpScares: [scareAt(const Duration(minutes: 1))],
);

/// The visible header back buttons, whether on a screen or flying.
final headerBack = find.byWidgetPredicate(
  (widget) => widget is GlassIconButton && widget.glyph == AppGlyph.back,
);

/// The visible header titles: only `ScreenHeader` draws a [WholeWordText].
final headerTitle = find.byType(WholeWordText);

final movieScreen = find.byType(MovieScreen);
final readyScreen = find.byType(ReadyScreen);
final watchButton = find.text(MovieScreen.watchLabel);

/// Where the back button and title rest.
typedef HeaderRects = ({Rect back, Rect title});

HeaderRects headerRects(WidgetTester tester) =>
    (back: tester.getRect(headerBack), title: tester.getRect(headerTitle));

/// Opens [movie] from the list and waits for its Movie screen.
Future<AppHarness> openMovieScreen(
  WidgetTester tester, {
  List<Movie>? movies,
  Movie? movie,
}) async {
  final shown = movie ?? sharedMovie;
  final app = AppHarness(movies ?? [shown]);
  await app.pump(tester);
  await app.openMovie(tester, shown.title);
  return app;
}

/// Taps [target] and pumps to the first visible frame of its push: the push
/// frame itself is offstage while the hero controller measures it.
Future<void> tapToPush(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await tester.pump();
  await tester.pump();
}

/// The opacity [finder]'s widget is drawn with: every fade above it
/// multiplied, so a fading route shows.
double effectiveOpacity(WidgetTester tester, Finder finder) {
  var opacity = 1.0;
  tester.element(finder).visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if (widget is Opacity) opacity *= widget.opacity;
    if (widget is FadeTransition) opacity *= widget.opacity.value;
    return true;
  });
  return opacity;
}

/// Expects exactly one header, at [rest] and fully opaque.
void expectHeaderAtRest(WidgetTester tester, HeaderRects rest) {
  expect(headerBack, findsOneWidget);
  expect(headerTitle, findsOneWidget);
  expect(headerRects(tester), rest);
  expect(effectiveOpacity(tester, headerBack), 1);
  expect(effectiveOpacity(tester, headerTitle), 1);
}

/// Pumps [total] in [frames] steps, expecting the header at [rest] in each.
Future<void> expectHeaderStillFor(
  WidgetTester tester,
  HeaderRects rest,
  Duration total, {
  int frames = 12,
}) async {
  expectHeaderAtRest(tester, rest);
  for (var frame = 0; frame < frames; frame++) {
    await tester.pump(total ~/ frames);
    expectHeaderAtRest(tester, rest);
  }
}

/// Header back buttons drawn outside both screens: a hero shuttle.
int flyingBackButtons(WidgetTester tester) {
  int count(Finder finder) => finder.evaluate().length;
  return count(headerBack) -
      count(find.descendant(of: movieScreen, matching: headerBack)) -
      count(find.descendant(of: readyScreen, matching: headerBack));
}
