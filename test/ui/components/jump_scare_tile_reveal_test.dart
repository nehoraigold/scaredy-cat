import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'jump_scare_tile_motion_harness.dart';

void main() {
  testWidgets('#328 E-5: a scare with no scroll view above it opens cleanly', (
    tester,
  ) async {
    await pumpTiles(tester, [doorSlam, mirror]);

    await tapTile(tester, 'Minor');
    await tester.pumpAndSettle();

    expect(find.byType(Scrollable), findsNothing);
    expect(find.text(mirror.description), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
