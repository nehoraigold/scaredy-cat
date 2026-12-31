import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/app_name.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/screen_parts/app_header.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/sample_movies.dart';
import '../find_logo.dart';
import '../material_app_harness.dart';
import 'movies_screen_harness.dart';

final _headerCat = findLogo(LogoExpression.normal, size: AppSizes.logoMark);
final _confusedCat = findLogo(
  LogoExpression.confused,
  size: AppSizes.logoStatus,
);

void main() {
  testWidgets('#159 AC-1: the header shows the normal cat before the name', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, SampleMovies.two);

    final inHeader = find.descendant(
      of: find.byType(AppHeader),
      matching: _headerCat,
    );
    expect(inHeader, findsOneWidget);
    expect(
      tester.getTopRight(inHeader).dx,
      lessThan(tester.getTopLeft(find.text(appName, findRichText: true)).dx),
    );
  });

  testWidgets('#159 AC-2, #204, #248: About shows the happy cat '
      'aboutBodyBottom below the body', (tester) async {
    await pumpInMaterialApp(tester, const AboutScreen());

    final cat = findLogo(LogoExpression.happy, size: AppSizes.logoHero);
    expect(cat, findsOneWidget);
    expect(
      tester.getTopLeft(cat).dy -
          tester.getBottomLeft(find.text(AboutScreen.body)).dy,
      AppSpacing.aboutBodyBottom,
    );
  });

  testWidgets('#159 AC-4: a search with no match shows the confused cat', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, SampleMovies.two);

    await searchMovies(tester, 'zzz');

    expect(_confusedCat, findsOneWidget);
    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
    expect(find.text(MoviesScreen.emptyDetail), findsOneWidget);
  });

  testWidgets('#159 E-5: the confused cat shows only while nothing matches', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, SampleMovies.two);

    for (final query in ['z', 'zz', '', 'zzz', 'quiet', 'q', 'zq']) {
      await searchMovies(tester, query);
      final hasCards = find.byType(MovieRow).evaluate().isNotEmpty;
      expect(_confusedCat, hasCards ? findsNothing : findsOneWidget);
    }
  });

  testWidgets('#159 AC-11: the header and About expose only their text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpMoviesScreen(tester, SampleMovies.two);

    expect(find.bySemanticsLabel(appName), findsOneWidget);
    await pumpInMaterialApp(tester, const AboutScreen());
    expect(find.bySemanticsLabel(appName), findsNothing);
    expect(find.bySemanticsLabel(AboutScreen.heading), findsOneWidget);
    semantics.dispose();
  });
}
