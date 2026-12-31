import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_name.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/screen_parts/app_header.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../../fakes/fake_asset_bundle.dart';
import '../../fakes/sample_movies.dart';
import '../find_logo.dart';
import '../golden/precache_logos.dart';
import '../screens/movies_screen_harness.dart';
import 'component_harness.dart';

const _markSize = Size.square(AppSizes.logoMark);
final _mark = find.descendant(
  of: find.byType(AppHeader),
  matching: findLogo(LogoExpression.normal),
);
final _name = find.descendant(
  of: find.byType(AppHeader),
  matching: find.text(appName, findRichText: true),
);

void main() {
  testWidgets('#169 AC-2: the Movies header cat is 56 dp beside the name', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, SampleMovies.two);

    expect(tester.getSize(_mark), const Size.square(56));
    expect(_name, findsOneWidget);
  });

  testWidgets('#169 E-2: at 1x text the header fits a 320 dp phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AppHeader())),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(_mark), _markSize);
    expect(tester.getRect(_name).right, lessThanOrEqualTo(320));
  });

  testWidgets('#169 E-3: a missing logo leaves an empty 56 dp box', (
    tester,
  ) async {
    final empty = FakeAssetBundle();
    await pumpComponent(
      tester,
      DefaultAssetBundle(bundle: empty, child: const AppHeader()),
    );
    await tester.runAsync(() => Future<void>.delayed(Durations.long2));
    await tester.pump();

    expect(empty.loadedKeys, contains(LogoExpression.normal.assetPath));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(_mark), _markSize);
  });

  testWidgets('#169 E-4: precacheLogos loads all four no-fur assets', (
    tester,
  ) async {
    await precacheLogos(tester);

    expect(tester.takeException(), isNull);
  });

  testWidgets('#169 E-5: the name is centered on the 56 dp cat', (
    tester,
  ) async {
    await pumpComponent(tester, const AppHeader());

    expect(
      tester.getCenter(_name).dy,
      moreOrLessEquals(tester.getCenter(_mark).dy, epsilon: 1),
    );
  });
}
