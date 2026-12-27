import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/collapsible_section.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../expand_scare_list.dart';

void main() {
  test('AC-5: the Movie screen declares no private heading', () {
    final source = File('lib/ui/screens/movie_screen.dart').readAsStringSync();

    expect(source, isNot(contains('_SectionHeading')));
  });

  // #108 replaced the SectionHeading with the collapsible section's header.
  testWidgets('#108: the scare list heading is a CollapsibleSection header', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final movie = movieWithScaresAt('Two Scares', [seconds(60)]);
    final app = AppHarness([movie]);
    await app.pump(tester);
    await app.openMovie(tester, movie.title);

    expect(
      find.descendant(
        of: find.byType(CollapsibleSection),
        matching: scareListHeader,
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Jump scares'), findsOneWidget);
    semantics.dispose();
  });
}
