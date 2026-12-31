import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/motion/fade_switcher.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

import '../navigation/screen_slide_harness.dart';
import '../screens/timer_phase_motion_harness.dart';

Widget _button(String label, VoidCallback onTap) =>
    TextButton(key: ValueKey(label), onPressed: onTap, child: Text(label));

Future<void> _pumpSwitcher(WidgetTester tester, Widget child) =>
    tester.pumpWidget(
      MaterialApp(
        home: Center(child: FadeSwitcher(child: child)),
      ),
    );

void main() {
  testWidgets('AC-32: mid-fade the leaving child has no semantics and no '
      'taps, and the entering one has both', (tester) async {
    final semantics = tester.ensureSemantics();
    final taps = <String>[];
    await _pumpSwitcher(tester, _button('Old', () => taps.add('Old')));

    await _pumpSwitcher(tester, _button('New', () => taps.add('New')));
    expect(find.semantics.byLabel('New'), findsOne);
    expect(find.semantics.byLabel('Old'), findsNothing);
    await tester.pump(halfFade);

    // The two overlap, so a tap aimed at the old one reaches the new one.
    await tester.tap(find.text('Old'), warnIfMissed: false);
    expect(taps, isNot(contains('Old')));
    taps.clear();
    await tester.tap(find.text('New'));
    expect(taps, ['New']);
    semantics.dispose();
  });

  testWidgets('AC-32: the play/pause control tapped mid-cross-fade toggles '
      'once', (tester) async {
    final app = await startTimer(tester);

    await tapToMidFade(tester, pauseControl, halfFade);
    await tester.tap(playControl);
    await tester.pumpAndSettle();

    expect(app.clock.isRunning, isTrue);
    expect(nextLabel, findsOneWidget);
    expect(pausedLabel, findsNothing);
  });

  testWidgets('AC-33: mid-fade only the new label is a live region, so it '
      'is announced once', (tester) async {
    final semantics = tester.ensureSemantics();
    await startTimer(tester);

    await tester.tap(pauseControl);
    await tester.pump();

    expect(find.semantics.byLabel(PlaybackPhaseLabel.paused), findsOne);
    expect(find.semantics.byLabel(PlaybackPhaseLabel.next), findsNothing);
    expect(
      tester.getSemantics(pausedLabel),
      isSemantics(label: PlaybackPhaseLabel.paused, isLiveRegion: true),
    );
    semantics.dispose();
  });
}
