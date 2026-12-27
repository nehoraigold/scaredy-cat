import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/section_heading.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';

void main() {
  test('AC-5: the Movie screen declares no private heading', () {
    final source = File('lib/ui/screens/movie_screen.dart').readAsStringSync();

    expect(source, isNot(contains('_SectionHeading')));
  });

  testWidgets('AC-5: the scare list heading is a SectionHeading', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final movie = movieWithScaresAt('Two Scares', [seconds(60)]);
    final app = AppHarness([movie]);
    await app.pump(tester);
    await app.openMovie(tester, movie.title);

    final heading = find.byType(SectionHeading);
    expect(heading, findsOneWidget);
    expect(
      find.descendant(of: heading, matching: find.text('Jump scares')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Jump scares'), findsOneWidget);
    semantics.dispose();
  });
}
