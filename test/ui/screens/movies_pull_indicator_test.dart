import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/scrolling/pull_refresh_space.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../pull_to_refresh_driver.dart';

T _inIndicator<T extends Widget>(WidgetTester tester) => tester.widget<T>(
  find.descendant(of: PullToRefreshDriver.indicator, matching: find.byType(T)),
);

Future<AppHarness> _launched(WidgetTester tester) async {
  final app = PullToRefreshDriver.backendApp();
  await app.pump(tester);
  await tester.pumpAndSettle();
  return app;
}

void main() {
  testWidgets('AC-5: pulling fades in a muted arrow hidden from screen '
      'readers; armed it is bright and says Release to update', (tester) async {
    final semantics = tester.ensureSemantics();
    await _launched(tester);
    final scheme = Theme.of(tester.element(PullToRefreshDriver.list))
        .colorScheme;

    final pulling = await PullToRefreshDriver.pull(tester, distance: 40);
    expect(_inIndicator<Opacity>(tester).opacity, lessThan(1));
    expect(_inIndicator<GlyphIcon>(tester).color, scheme.onSurfaceVariant);
    expect(find.bySemanticsLabel(MoviesScreen.refreshArmed), findsNothing);
    await pulling.up();
    await tester.pumpAndSettle();

    final armed = await PullToRefreshDriver.pull(tester);
    expect(_inIndicator<Opacity>(tester).opacity, 1);
    expect(_inIndicator<GlyphIcon>(tester).color, scheme.secondary);
    expect(find.bySemanticsLabel(MoviesScreen.refreshArmed), findsOneWidget);

    await armed.up();
    await tester.pump();
    await tester.pump(PullToRefreshDriver.springBack);
    expect(find.bySemanticsLabel(MoviesScreen.refreshing), findsOneWidget);
    await PullToRefreshDriver.finishRefresh(tester);
    semantics.dispose();
  });

  testWidgets('AC-7: while refreshing the arrow turns once a second', (
    tester,
  ) async {
    await _launched(tester);
    await PullToRefreshDriver.pullAndRelease(tester);
    double turns() => _inIndicator<RotationTransition>(tester).turns.value;
    final start = turns();

    await tester.pump(const Duration(milliseconds: 500));
    expect(turns() - start, closeTo(0.5, 0.02));
    await tester.pump(const Duration(milliseconds: 250));
    expect(turns() - start, closeTo(0.75, 0.02));

    await PullToRefreshDriver.finishRefresh(tester);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-7: under $name the arrow stays still, the hold still '
        'lasts a second, and the slide back is instant', (tester) async {
      useReduceMotionSetting(tester, setting);
      await _launched(tester);
      await PullToRefreshDriver.pullAndRelease(tester);

      await tester.pump(const Duration(milliseconds: 500));
      expect(_inIndicator<RotationTransition>(tester).turns.value, 0);
      expect(PullToRefreshDriver.holdExtent(tester), AppSizes.refreshHold);

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(PullToRefreshDriver.holdExtent(tester), 0);
    });
  }

  testWidgets('AC-9: a second pull while refreshing starts no second '
      'request', (tester) async {
    final app = await _launched(tester);
    await PullToRefreshDriver.pullAndRelease(tester);
    expect(app.reader.callCount, 2);

    await PullToRefreshDriver.pullAndRelease(tester);
    await PullToRefreshDriver.finishRefresh(tester);

    expect(app.reader.callCount, 2);
  });

  testWidgets('AC-40: a bundled build has no pull space, default physics, '
      'and a drag at the top downloads nothing', (tester) async {
    final app = AppHarness(SampleMovies.two);
    await app.pump(tester);
    await tester.pumpAndSettle();

    await tester.drag(PullToRefreshDriver.list, const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(find.byType(PullRefreshSpace, skipOffstage: false), findsNothing);
    final physics = tester
        .widget<CustomScrollView>(PullToRefreshDriver.list)
        .physics;
    expect(physics?.parent, isNull, reason: 'the default, with no bounce');
    expect(app.reader.callCount, 1);
  });
}
