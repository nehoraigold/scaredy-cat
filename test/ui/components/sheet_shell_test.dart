import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/sheets/sheet_shell.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import 'component_harness.dart';

const _heading = 'Pick a number';
const _opener = 'Open';
const _topInset = 40.0;

final _sheet = find.byType(SheetShell);
final _barrier = find.byType(ModalBarrier).last;

// An animation is done only once its time has passed its duration.
final _pastSheet = AppMotion.sheet + const Duration(milliseconds: 1);

/// Every way to leave the sheet without choosing, by name.
final _dismissals = <String, Future<void> Function(WidgetTester tester)>{
  'a tap outside': (tester) => tester.tapAt(const Offset(10, 10)),
  'a swipe down': (tester) => tester.timedDrag(
    find.text(_heading),
    Offset(0, tester.getSize(_sheet).height),
    const Duration(seconds: 1),
  ),
  'system Back': (tester) => tester.binding.handlePopRoute(),
};

/// Opens a sheet [bodyHeight] tall that answers 1 or 2, and returns the
/// answers.
Future<List<int?>> _pumpOpener(
  WidgetTester tester, {
  double bodyHeight = 20,
}) async {
  final answers = <int?>[];
  Widget action(int answer) => Builder(
    builder: (context) => PrimaryActionButton(
      label: '$answer',
      onPressed: () => SheetShell.close(context, answer),
    ),
  );
  final sheet = SheetShell(
    heading: _heading,
    body: SizedBox(height: bodyHeight),
    actions: [action(1), action(2)],
  );
  await pumpComponent(
    tester,
    Builder(
      builder: (context) => TextButton(
        onPressed: () => unawaited(
          SheetShell.show<int>(context, sheet: sheet).then(answers.add),
        ),
        child: const Text(_opener),
      ),
    ),
  );
  return answers;
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text(_opener));
  await tester.pumpAndSettle();
}

void main() {
  _dismissals.forEach((name, dismiss) {
    testWidgets('#541 AC-13: $name closes the sheet and answers null', (
      tester,
    ) async {
      final answers = await _pumpOpener(tester);
      await _open(tester);

      await dismiss(tester);
      await tester.pumpAndSettle();

      expect(_sheet, findsNothing);
      expect(answers, [null]);
    });
  });

  testWidgets('#541 AC-13: each action answers its own value', (tester) async {
    final answers = await _pumpOpener(tester);

    for (final answer in [2, 1]) {
      await _open(tester);
      await tester.tap(find.text('$answer'));
      await tester.pumpAndSettle();
    }

    expect(answers, [2, 1]);
  });

  testWidgets('#541 AC-13: the barrier is labeled Dismiss and says what a tap '
      'does', (tester) async {
    await _pumpOpener(tester);
    await _open(tester);

    final barrier = tester.widget<ModalBarrier>(_barrier);
    final words = MaterialLocalizations.of(tester.element(_sheet));
    expect(barrier.semanticsLabel, SheetShell.dismissLabel);
    expect(
      barrier.semanticsOnTapHint,
      words.scrimOnTapHint(words.bottomSheetLabel),
    );
  });

  testWidgets('#541 AC-13: it opens and closes over AppMotion.sheet', (
    tester,
  ) async {
    await _pumpOpener(tester);

    await tester.tap(find.text(_opener));
    await tester.pump();
    await tester.pump(AppMotion.sheet ~/ 2);
    final midway = tester.getTopLeft(_sheet).dy;
    await tester.pump(_pastSheet - AppMotion.sheet ~/ 2);
    final resting = tester.getTopLeft(_sheet).dy;
    expect(midway, greaterThan(resting));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(_sheet).dy, resting);

    await tester.tap(find.text('1'));
    await tester.pump();
    await tester.pump(AppMotion.sheet ~/ 2);
    expect(_sheet, findsOneWidget);
    await tester.pump(_pastSheet - AppMotion.sheet ~/ 2);
    await tester.pump();
    expect(_sheet, findsNothing);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('#541 AC-13: with $name it opens and closes at once', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      await _pumpOpener(tester);

      await tester.tap(find.text(_opener));
      await tester.pump();
      final firstTop = tester.getTopLeft(_sheet).dy;
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(_sheet).dy, firstTop);

      await tester.tap(find.text('1'));
      await tester.pump();
      expect(_sheet, findsNothing);
    });
  }

  testWidgets('#541 AC-13: a tall sheet stays below the top safe area', (
    tester,
  ) async {
    await _pumpOpener(tester, bodyHeight: 2000);
    tester.view
      ..padding = const FakeViewPadding(top: _topInset)
      ..viewPadding = const FakeViewPadding(top: _topInset);
    await tester.pump();
    await _open(tester);

    expect(tester.getTopLeft(_sheet).dy, _topInset);
    expect(tester.takeException(), isNull);
  });
}
