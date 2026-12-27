import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_scare_list.dart';

/// The Movie screen's scare list header, which starts collapsed.
final scareListHeader = find.text(MovieScareList.heading);

/// The open Movie screen's own scrolling list, not the list behind it.
final movieScreenScrollable = find
    .descendant(of: find.byType(MovieScreen), matching: find.byType(Scrollable))
    .first;

/// On an open Movie screen, scrolls to the "Jump scares" header (the list
/// builds lazily, so at large text it may not exist yet), taps it so the list
/// shows, and settles.
Future<void> expandScareList(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    scareListHeader,
    100,
    scrollable: movieScreenScrollable,
  );
  // The list may build the header just below the fold, in its cache extent.
  await tester.ensureVisible(scareListHeader);
  await tester.pumpAndSettle();
  await tester.tap(scareListHeader);
  await tester.pumpAndSettle();
}
