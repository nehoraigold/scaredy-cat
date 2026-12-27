import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';
import 'package:scaredy_cat/ui/components/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/components/next_scare_card.dart';

import '../../fakes/scare_visibilities.dart';
import 'component_harness.dart';

const _scare = JumpScare(
  time: Duration(minutes: 1),
  description: 'Ghost in mirror',
  type: JumpScareType.major,
);

final _icon = find.byIcon(JumpScareTypeStyle.of(JumpScareType.major).icon);

Future<void> _pump(WidgetTester tester, ScareVisibility visibility) =>
    pumpComponent(tester, NextScareCard(scare: _scare, visibility: visibility));

void main() {
  testWidgets('AC-44: intensity only shows the icon and word', (tester) async {
    await _pump(tester, visibilityWith(revealEverything, description: false));

    expect(find.text('Major scare'), findsOneWidget);
    expect(_icon, findsOneWidget);
    expect(find.text(_scare.description), findsNothing);
  });

  testWidgets('AC-44: intensity and description show both', (tester) async {
    await _pump(tester, revealEverything);

    expect(find.text('Major scare'), findsOneWidget);
    expect(find.text(_scare.description), findsOneWidget);
  });

  testWidgets('AC-44: intensity false hides the icon and the word', (
    tester,
  ) async {
    await _pump(tester, visibilityWith(revealEverything, intensity: false));

    expect(find.text('Major scare'), findsNothing);
    expect(_icon, findsNothing);
    expect(find.text(_scare.description), findsOneWidget);
  });

  test('AC-28, AC-33: the label adds the description only when shown', () {
    expect(
      NextScareCard.semanticsLabel(
        _scare,
        visibilityWith(revealEverything, description: false),
      ),
      'Next scare: major',
    );
    expect(
      NextScareCard.semanticsLabel(_scare, revealEverything),
      'Next scare: major. Ghost in mirror',
    );
    expect(
      NextScareCard.semanticsLabel(
        _scare,
        visibilityWith(revealEverything, intensity: false, description: false),
      ),
      'Next scare',
    );
  });
}
