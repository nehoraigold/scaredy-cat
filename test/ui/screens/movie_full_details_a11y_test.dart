import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/jump_scares/no_jump_scares_card.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_idle_layout.dart';

import '../../fakes/full_movie.dart';
import 'full_movie_harness.dart';
import 'movie_page_harness.dart';
import 'movie_timer_harness.dart';

/// What a screen reader goes through, in order.
List<String> _heard(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    node.label,
];

/// Checks that each of [labels] is the whole label of exactly one node, and
/// that they're read in this order.
void _expectHeardInOrder(WidgetTester tester, List<String> labels) {
  final heard = _heard(tester);
  expect(heard.where(labels.contains), labels, reason: '$heard');
}

/// Checks that every text inside [finder] shows whole, however it wraps.
void _expectNoTextCutOff(WidgetTester tester, Finder finder) {
  final paragraphs = tester.renderObjectList<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText)),
  );
  expect(paragraphs, isNotEmpty);
  for (final paragraph in paragraphs) {
    final text = paragraph.text.toPlainText();
    expect(paragraph.didExceedMaxLines, isFalse, reason: text);
    expect(
      paragraph.size.height,
      greaterThanOrEqualTo(paragraph.textSize.height),
      reason: text,
    );
  }
}

void main() {
  testWidgets('#407 AC-21: each detail line and the cut note is one node, in '
      'reading order', (tester) async {
    final handle = tester.ensureSemantics();
    await openMoviePage(tester, buildFullMovie(), spoilerFree: false);

    _expectHeardInOrder(tester, [
      ...fullMovieSpokenLines,
      MovieScreen.watchLabel,
      MovieScreen.watchHint,
      scareTimesNote,
      MovieIdleLayout.jumpScaresHeading,
    ]);
    handle.dispose();
  });

  testWidgets('#407 AC-21: with no scares the cut note is read after the '
      'message', (tester) async {
    final handle = tester.ensureSemantics();
    final movie = buildFullMovie(jumpScares: const []);
    await openMoviePage(tester, movie, spoilerFree: false);

    _expectHeardInOrder(tester, [
      ...fullMovieSpokenLines,
      NoJumpScaresCard.message.text,
      noJumpScaresNote,
    ]);
    handle.dispose();
  });

  for (final (name, scares) in [
    ('scares', buildFullMovie().jumpScares),
    ('no scares', buildFullMovie(jumpScares: const []).jumpScares),
  ]) {
    testWidgets('#407 AC-22: at 2x text on a small phone, long details with '
        '$name wrap and stay reachable', (tester) async {
      useSurface(tester, phone);
      final movie = buildFullMovie(
        jumpScares: scares,
        genres: ['psychological thriller', 'science fiction', 'supernatural'],
        cut: '40th anniversary extended and restored',
      );
      await openMoviePage(tester, movie, spoilerFree: false);
      expect(tester.takeException(), isNull);
      _expectNoTextCutOff(tester, movieDetails);

      await tester.ensureVisible(cutNote);
      await tester.pumpAndSettle();
      expectFullyOnScreen(tester, cutNote);
      _expectNoTextCutOff(tester, cutNote);

      final page = find.descendant(
        of: find.byType(MovieIdleLayout),
        matching: find.byType(SingleChildScrollView),
      );
      await tester.drag(page, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
