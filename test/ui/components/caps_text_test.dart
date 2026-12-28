import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/ui/components/caps_text.dart';
import 'package:scaredy_cat/ui/components/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';

import 'component_harness.dart';
import 'scare_countdown_hero_harness.dart';

void main() {
  testWidgets('shows upper case and is read as written', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(tester, const CapsText('Next warning in'));

    expect(find.text('NEXT WARNING IN'), findsOneWidget);
    expect(find.bySemanticsLabel('Next warning in'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('passes style and alignment to the text', (tester) async {
    const style = TextStyle(fontSize: 31);
    await pumpComponent(
      tester,
      const CapsText('x', style: style, textAlign: TextAlign.center),
    );

    final text = tester.widget<Text>(find.text('X'));
    expect(text.style, style);
    expect(text.textAlign, TextAlign.center);
  });

  testWidgets('is not a heading on its own', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(tester, const CapsText('Plain'));

    expect(
      tester.getSemantics(find.text('PLAIN')),
      isSemantics(label: 'Plain', isHeader: false),
    );
    semantics.dispose();
  });

  testWidgets('#202 AC-21: the countdown hero label is sentence case, not '
      'CapsText', (tester) async {
    await pumpHero(tester, PlaybackStatus.playing, null);

    expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
    expect(find.text(PlaybackPhaseLabel.noMore.toUpperCase()), findsNothing);
    expect(
      find.descendant(
        of: find.byType(ScareCountdownHero),
        matching: find.byType(CapsText),
      ),
      findsNothing,
    );
  });
}
