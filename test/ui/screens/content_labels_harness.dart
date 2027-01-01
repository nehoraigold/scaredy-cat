import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/movies/content_label.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/spoilers/scare_visibility.dart';
import 'package:scaredy_cat/ui/components/movies/content_label_sheet.dart';
import 'package:scaredy_cat/ui/components/movies/content_label_tag.dart';
import 'package:scaredy_cat/ui/components/movies/content_label_tags.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/now_playing_screen_frame.dart';
import 'package:scaredy_cat/ui/navigation/routes/screen_slide_route.dart';
import 'package:scaredy_cat/ui/navigation/routes/start_background_warning_check.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_idle_layout.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/session_start.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import 'movie_timer_harness.dart';

/// Placeholder names, because the app has only one real category. They need
/// more than two rows on a phone, whatever the font.
const manyNames = [
  'gore',
  'body horror',
  'animal harm',
  'flashing lights',
  'needles',
  'drowning',
  'spiders',
  'vomit',
];

/// Placeholder names that fit in two rows at 1x text, whatever the font.
const fewNames = ['gore', 'needles', 'spiders'];

final labelTags = find.byType(ContentLabelTags);
final labelSheet = find.byType(ContentLabelSheet);
final closeSheetButton = find.text(ContentLabelSheet.closeLabel);

/// The tag with [text] on the page, not one in the sheet.
Finder tagOf(String text) => find.descendant(
  of: labelTags,
  matching: find.widgetWithText(ContentLabelTag, text),
);

/// A movie labeled for gore, with every detail and one scare by default.
Movie goreMovie({
  String title = 'Red Film',
  List<JumpScare>? jumpScares,
  Duration? runtime = const Duration(hours: 1, minutes: 52),
}) => buildMovie(
  title: title,
  year: '1963',
  director: 'Robert Wise',
  runtime: runtime,
  jumpScares: jumpScares ?? [scareAt(seconds(5))],
  contentLabels: {ContentLabel.gore},
);

/// Pumps the app on a phone and opens a Movie page with these label [names].
Future<AppHarness> openLabelsPage(
  WidgetTester tester,
  List<String> names, {
  Size surface = phone,
  double textScale = 1,
}) async {
  useSurface(tester, surface, textScale: textScale);
  final app = AppHarness([goreMovie()]);
  await app.pump(tester);
  await pushLabelsPage(tester, names);
  return app;
}

/// Pushes a Movie page with these label [names] over the running app.
Future<void> pushLabelsPage(WidgetTester tester, List<String> names) async {
  final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
  unawaited(
    navigator.push(
      ScreenSlideRoute<void>(
        builder: (_) => ChangeNotifierProvider(
          create: startBackgroundWarningCheck,
          child: _LabelsPage(goreMovie(), names),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Taps the block of tags, which must have a "…", and waits for the sheet.
Future<void> openLabelSheet(WidgetTester tester) async {
  await tester.tap(labelTags);
  await tester.pumpAndSettle();
  expect(labelSheet, findsOneWidget);
}

/// The page's tags as rows of texts, read from where they are on screen.
List<List<String>> shownTagRows(WidgetTester tester) {
  final rows = <double, List<String>>{};
  final tags = find.descendant(
    of: labelTags,
    matching: find.byType(ContentLabelTag),
  );
  for (final tag in tester.widgetList<ContentLabelTag>(tags)) {
    final middle = tester.getCenter(find.byWidget(tag)).dy.roundToDouble();
    rows.putIfAbsent(middle, () => []).add(tag.text);
  }
  return rows.values.toList();
}

/// The Movie page as `MovieScreen` builds it, but with any label names.
class _LabelsPage extends StatelessWidget {
  const _LabelsPage(this.movie, this.names);

  final Movie movie;
  final List<String> names;

  @override
  Widget build(BuildContext context) => NowPlayingScreenFrame.scrollAwareFade(
    builder: (_) => MovieIdleLayout(
      movie,
      contentLabels: names,
      visibility: ScareVisibility.everything.moviePage,
      onWatch: () => unawaited(SessionStart.watch(context, movie)),
    ),
    ownMovie: movie,
  );
}
