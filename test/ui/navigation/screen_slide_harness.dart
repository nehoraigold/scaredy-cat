import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/routes/screen_slide_route.dart';
import 'package:scaredy_cat/ui/navigation/routes/screen_slide_transition.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

const homeKey = Key('home');
const pageKey = Key('page');
const pageButtonLabel = 'Page button';

final home = find.byKey(homeKey);
final page = find.byKey(pageKey);
final pageButton = find.text(pageButtonLabel);

/// Half of [AppMotion.screenEnter], for checks midway through a push.
final halfEnter = AppMotion.screenEnter ~/ 2;

/// Half of [AppMotion.screenExit], for checks midway through a pop.
final halfExit = AppMotion.screenExit ~/ 2;

/// Half of [AppMotion.fade], for checks midway through a content swap.
final halfFade = AppMotion.fade ~/ 2;

/// A bare app whose home can push a [ScreenSlideRoute] page, so a test sees
/// the route's own transition without the rest of the app.
Future<NavigatorState> pumpRouteHost(
  WidgetTester tester, {
  TargetPlatform platform = TargetPlatform.android,
  TextDirection textDirection = TextDirection.ltr,
  EdgeInsets padding = EdgeInsets.zero,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(platform: platform),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(padding: padding),
        child: Directionality(textDirection: textDirection, child: child!),
      ),
      home: const Scaffold(
        key: homeKey,
        body: Center(child: Text('Home')),
      ),
    ),
  );
  return tester.state<NavigatorState>(find.byType(Navigator));
}

/// Pushes the test page and pumps to its first visible frame, still at the
/// start of its transition: the push frame itself is offstage while the
/// app's hero controller measures it.
Future<ScreenSlideRoute<void>> pushPage(
  WidgetTester tester,
  NavigatorState navigator, {
  VoidCallback? onTap,
}) async {
  final route = ScreenSlideRoute<void>(
    builder: (_) => Scaffold(
      key: pageKey,
      body: Center(
        child: TextButton(
          onPressed: onTap ?? () {},
          child: const Text(pageButtonLabel),
        ),
      ),
    ),
  );
  navigator.push(route);
  await tester.pump();
  await tester.pump();
  return route;
}

/// The opacity [ScreenSlideTransition] gives [screen].
double slideOpacity(WidgetTester tester, Finder screen) => tester
    .widget<Opacity>(
      find
          .descendant(
            of: find.ancestor(
              of: screen,
              matching: find.byType(ScreenSlideTransition),
            ),
            matching: find.byType(Opacity),
          )
          .first,
    )
    .opacity;

/// How far [screen] sits from its resting left edge, positive to the right.
double slideOffset(WidgetTester tester, Finder screen) =>
    tester.getTopLeft(screen).dx;

bool isStrictlyBetween(double value, double low, double high) =>
    value > low && value < high;
