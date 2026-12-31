import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';

void main() {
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
