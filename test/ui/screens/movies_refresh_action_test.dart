import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/scrolling/pull_to_refresh_scroll_view.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../pull_to_refresh_driver.dart';
import '../record_platform_messages.dart';

const _action = CustomSemanticsAction(label: MoviesScreen.refreshAction);

/// The semantics node that carries "Update movie list", or null.
SemanticsNode? _actionNode(WidgetTester tester) {
  final id = CustomSemanticsAction.getIdentifier(_action);
  SemanticsNode? found;
  bool visit(SemanticsNode node) {
    final ids = node.getSemanticsData().customSemanticsActionIds ?? const [];
    if (ids.contains(id)) found = node;
    node.visitChildren(visit);
    return found == null;
  }

  _semanticsOwner(tester).rootSemanticsNode!.visitChildren(visit);
  return found;
}

SemanticsOwner _semanticsOwner(WidgetTester tester) =>
    tester.binding.renderViews.first.owner!.semanticsOwner!;

Future<void> _runAction(WidgetTester tester) async {
  _semanticsOwner(tester).performAction(
    _actionNode(tester)!.id,
    SemanticsAction.customAction,
    CustomSemanticsAction.getIdentifier(_action),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('AC-13: "Update movie list" refreshes once and announces '
      'Movies updated', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = PullToRefreshDriver.backendApp();
    await app.pump(tester);
    await tester.pumpAndSettle();
    final announced = recordAnnouncements(tester);

    await _runAction(tester);

    expect(app.reader.callCount, 2);
    expect(find.text(SampleMovies.quietFilm.title), findsOneWidget);
    expect(announced, [MoviesScreen.refreshed]);
    semantics.dispose();
  });

  testWidgets('AC-13: a failed "Update movie list" announces nothing', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final app = PullToRefreshDriver.backendApp();
    await app.pump(tester);
    await tester.pumpAndSettle();
    final announced = recordAnnouncements(tester);
    app.reader.failNext(const MovieNetworkFailure());

    await _runAction(tester);

    expect(app.reader.callCount, 2);
    expect(announced, isNot(contains(MoviesScreen.refreshed)));
    semantics.dispose();
  });

  testWidgets('AC-14: a bundled build has no "Update movie list"', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await AppHarness(SampleMovies.two).pump(tester);
    await tester.pumpAndSettle();

    expect(find.byType(PullToRefreshScrollView), findsOneWidget);
    expect(_actionNode(tester), isNull);
    semantics.dispose();
  });
}
