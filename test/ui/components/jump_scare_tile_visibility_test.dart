import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/jump_scare_type_style.dart';

import '../../fakes/scare_visibilities.dart';
import 'component_harness.dart';

const _scare = JumpScare(
  time: Duration(seconds: 65),
  description: 'Door slams',
  type: JumpScareType.major,
);

const _time = '0:01:05';

Future<void> _pump(WidgetTester tester, ScareVisibility visibility) =>
    pumpComponent(tester, JumpScareTile(_scare, visibility: visibility));

void main() {
  testWidgets('AC-45: description false has no chevron and never expands', (
    tester,
  ) async {
    await _pump(tester, visibilityWith(revealEverything, description: false));

    expect(find.byIcon(JumpScareTile.collapsedIcon), findsNothing);
    await tester.tap(find.text(_time));
    await tester.pumpAndSettle();

    expect(find.text(_scare.description), findsNothing);
    expect(find.byIcon(JumpScareTile.expandedIcon), findsNothing);
  });

  testWidgets('AC-45: intensity false hides the type label and icon', (
    tester,
  ) async {
    await _pump(tester, visibilityWith(revealEverything, intensity: false));

    expect(find.text(_time), findsOneWidget);
    expect(find.text('Major'), findsNothing);
    expect(
      find.byIcon(JumpScareTypeStyle.of(JumpScareType.major).icon),
      findsNothing,
    );
  });
}
