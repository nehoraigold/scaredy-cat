import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/navigation/tabs/swipeable_tab_pages.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import 'now_playing_harness.dart';

final _card = find.descendant(
  of: nowPlayingBar,
  matching: find.byType(GlassSurface),
);
final _navigationBar = find.byType(GlassTabBar);

Finder get _bottomSlot =>
    find.ancestor(of: _navigationBar, matching: find.byType(Column)).first;

/// Whether any render object between the card and the [Scaffold] clips.
bool _clipsAboveCard(WidgetTester tester) {
  var clips = false;
  tester.element(_card).visitAncestorElements((element) {
    if (element.widget is Scaffold) return false;
    final render = element.renderObject;
    clips |=
        render is RenderClipRect ||
        render is RenderClipRRect ||
        render is RenderClipPath;
    return true;
  });
  return clips;
}

void main() {
  testWidgets('AC-17, #200: the card has a 12 dp gap above it, 10 to the tab '
      'bar, and lines up with the tab bar 16 from each side', (tester) async {
    await playThenLeave(tester);

    final card = tester.getRect(_card);
    final tabs = tester.getRect(_navigationBar);
    expect(tabs.top - card.bottom, 10);
    expect(card.top - tester.getTopLeft(nowPlayingBar).dy, 12);
    expect(card.left, 16);
    expect(tabs.left, card.left);
    expect(_clipsAboveCard(tester), isFalse);
  });

  testWidgets('AC-18: a hidden bar leaves no height above the nav bar', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    expect(nowPlayingBar, findsNothing);
    expect(
      tester.getSize(_bottomSlot).height,
      tester.getSize(_navigationBar).height,
    );
  });

  testWidgets('E-10, #200 AC-7: tab content scrolls behind the bar, and the '
      'last row still scrolls clear of it', (tester) async {
    await playThenLeave(tester);
    final barTop = tester.getTopLeft(nowPlayingBar).dy;

    expect(
      tester.getBottomLeft(find.byType(SwipeableTabPages)).dy,
      tester.getSize(find.byType(Scaffold)).height,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.byType(MovieRow).last).dy,
      lessThanOrEqualTo(barTop),
    );
  });
}
