import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../large_text_phone.dart';
import 'screen_slide_harness.dart';
import 'shared_header_harness.dart';

final _instruction = find.text(ReadyScreen.instruction);

TextStyle? _titleStyle(WidgetTester tester) => tester
    .renderObject<RenderParagraph>(
      find.descendant(of: headerTitle, matching: find.byType(RichText)),
    )
    .text
    .style;

void main() {
  testWidgets('AC-1 and E-2: Watch Movie keeps the back button and title '
      'still and opaque in every frame of the push', (tester) async {
    await openMovieScreen(tester);
    final rest = headerRects(tester);

    await tapToPush(tester, watchButton);
    await expectHeaderStillFor(tester, rest, AppMotion.screenEnter);
    await tester.pumpAndSettle();

    expect(find.descendant(of: readyScreen, matching: headerBack), findsOne);
    expectHeaderAtRest(tester, rest);
  });

  testWidgets('AC-2: the rest of Ready still slides and fades in', (
    tester,
  ) async {
    await openMovieScreen(tester);

    await tapToPush(tester, watchButton);
    final startX = tester.getTopLeft(_instruction).dx;
    expect(effectiveOpacity(tester, _instruction), lessThan(1));
    await tester.pumpAndSettle();

    expect(startX - tester.getTopLeft(_instruction).dx, AppMotion.slideOffset);
    expect(effectiveOpacity(tester, _instruction), 1);
  });

  testWidgets('AC-7: mid push and mid pop, Back and the title each have one '
      'semantics node', (tester) async {
    final semantics = tester.ensureSemantics();
    await openMovieScreen(tester);
    void expectOneEach() {
      expect(find.bySemanticsLabel('Back'), findsOneWidget);
      expect(find.bySemanticsLabel(sharedMovie.title), findsOneWidget);
    }

    await tapToPush(tester, watchButton);
    await tester.pump(halfEnter);
    expectOneEach();
    await tester.pumpAndSettle();

    await tester.tap(headerBack);
    await tester.pump();
    await tester.pump(halfExit);
    expectOneEach();
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  testWidgets('AC-11: a wrapped title at large text keeps Movie\'s rect in '
      'every frame', (tester) async {
    useLargeTextOnPhone(tester);
    const long = Movie(
      id: 'test-hill-house',
      title: 'The Haunting of Hill House Returns',
      jumpScares: [],
    );
    await openMovieScreen(tester, movie: long);
    final rest = headerRects(tester);
    expect(rest.title.height, greaterThan(rest.back.height));

    await tapToPush(tester, watchButton);
    await expectHeaderStillFor(tester, rest, AppMotion.screenEnter);
    await tester.pumpAndSettle();
    expectHeaderAtRest(tester, rest);
  });

  testWidgets('E-1: from a scrolled Movie, the header glides vertically '
      'with no jump, and its x never changes', (tester) async {
    await openMovieScreen(tester);
    await tester.drag(
      find.descendant(of: movieScreen, matching: find.byType(Scrollable)),
      const Offset(0, -60),
    );
    await tester.pumpAndSettle();
    final scrolledY = tester.getTopLeft(headerBack).dy;
    final x = tester.getTopLeft(headerBack).dx;

    await tapToPush(tester, watchButton);
    final ys = <double>[tester.getTopLeft(headerBack).dy];
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(AppMotion.screenEnter ~/ 12);
      expect(tester.getTopLeft(headerBack).dx, x);
      ys.add(tester.getTopLeft(headerBack).dy);
    }
    await tester.pumpAndSettle();
    final restY = tester.getTopLeft(headerBack).dy;

    expect(ys.first, scrolledY);
    expect(restY, greaterThan(scrolledY));
    final maxStep = (restY - scrolledY) / 4;
    for (final (index, y) in ys.skip(1).indexed) {
      expect(y, greaterThanOrEqualTo(ys[index]));
      expect(y - ys[index], lessThan(maxStep));
    }
    expect(restY - ys.last, lessThan(maxStep));
  });

  testWidgets('E-3: the flying title keeps its resting style, with no '
      'fallback underline', (tester) async {
    await openMovieScreen(tester);
    final resting = _titleStyle(tester);

    await tapToPush(tester, watchButton);
    await tester.pump(halfEnter);

    expect(flyingBackButtons(tester), 1);
    expect(_titleStyle(tester), resting);
    expect(_titleStyle(tester)?.decoration, isNot(TextDecoration.underline));
    await tester.pumpAndSettle();
  });
}
