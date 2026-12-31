import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/fake_movie_reader.dart';
import '../find_logo.dart';
import '../main_screen_harness.dart';
import '../material_app_harness.dart';

void main() {
  testWidgets('#52 AC-6, #204, #248: AboutScreen keeps its 20 sides, starts '
      '13 below the safe area and ends 20 above the bottom inset, which '
      'counts the bottom bar', (tester) async {
    await pumpInMaterialApp(tester, const AboutScreen());

    final paddings = find.descendant(
      of: find.byType(AboutScreen),
      matching: find.byType(SliverPadding),
    );
    final header = tester.widget<SliverPadding>(paddings.first);
    final content = tester.widget<SliverPadding>(paddings.last);

    expect(
      content.padding,
      const EdgeInsets.symmetric(horizontal: AppSpacing.screenEdge),
    );
    expect(
      header.padding,
      const EdgeInsets.fromLTRB(
        AppSpacing.screenEdge,
        AppSpacing.headerTop,
        AppSpacing.screenEdge,
        AppSpacing.none,
      ),
    );
    final endFinder = find
        .descendant(
          of: find.byType(SliverFillRemaining),
          matching: find.byType(Padding),
        )
        .first;
    final end = tester.widget<Padding>(endFinder);
    final bottomBar = MediaQuery.paddingOf(tester.element(endFinder)).bottom;
    expect(bottomBar, greaterThan(0));
    expect(
      end.padding,
      EdgeInsets.only(bottom: AppSpacing.screenEdge + bottomBar),
    );
  });

  testWidgets('AC-5b, #201: MovieScreen keeps its 20 sides, starts 13 below '
      'the safe area and ends clear of the bottom bar', (tester) async {
    await pumpInMaterialApp(tester, MovieScreen(testMovie));

    final scrollView = find.descendant(
      of: find.byType(MovieScreen),
      matching: find.byType(SingleChildScrollView),
    );
    final bottomBar = MediaQuery.paddingOf(tester.element(scrollView)).bottom;

    expect(bottomBar, greaterThan(0));
    expect(
      tester.widget<SingleChildScrollView>(scrollView).padding,
      EdgeInsets.fromLTRB(20, 13, 20, 20 + bottomBar),
    );
  });

  testWidgets('AC-5b and E-9: the load error shows a logoStatus cat, no icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      MainScreenHarness(FakeMovieReader.failing(const MovieNetworkFailure())),
    );
    await tester.pump();

    final inErrorView = find.descendant(
      of: find.byType(MovieLoadErrorView),
      matching: findLogo(LogoExpression.frustrated, size: AppSizes.logoStatus),
    );

    expect(tester.takeException(), isNull);
    expect(inErrorView, findsOneWidget);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('E-9: an empty movie list still renders', (tester) async {
    await tester.pumpWidget(MainScreenHarness(FakeMovieReader.returning([])));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
    // #159 E-6: an empty list from the backend shares the empty search view.
    expect(findLogo(LogoExpression.confused), findsOneWidget);
  });
}
