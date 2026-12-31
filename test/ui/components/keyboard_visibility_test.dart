import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/screen_parts/keyboard_visibility.dart';

import '../fake_system_insets.dart';

/// Pumps a child that adds what `isUpOf` says to the returned list each time
/// it builds, under a [KeyboardVisibility] if [hasVisibility].
Future<List<bool>> _pumpRecorder(
  WidgetTester tester, {
  required bool hasVisibility,
}) async {
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final answers = <bool>[];
  final recorder = Builder(
    builder: (context) {
      answers.add(KeyboardVisibility.isUpOf(context));
      return const SizedBox();
    },
  );
  await tester.pumpWidget(
    hasVisibility ? KeyboardVisibility(child: recorder) : recorder,
  );
  return answers;
}

void main() {
  testWidgets('#481 AC-15: isUpOf follows the keyboard, and rebuilds the '
      'child only when the answer changes', (tester) async {
    final answers = await _pumpRecorder(tester, hasVisibility: true);
    expect(answers, [false]);

    fakeSystemInsets(tester, keyboard: 300);
    await tester.pump();
    expect(answers, [false, true]);

    fakeSystemInsets(tester, keyboard: 250);
    await tester.pump();
    expect(answers, [false, true]);

    fakeSystemInsets(tester);
    await tester.pump();
    expect(answers, [false, true, false]);
  });

  testWidgets('#481 AC-15: with no KeyboardVisibility above, isUpOf is false', (
    tester,
  ) async {
    fakeSystemInsets(tester, keyboard: 300);

    final answers = await _pumpRecorder(tester, hasVisibility: false);

    expect(answers, [false]);
  });
}
