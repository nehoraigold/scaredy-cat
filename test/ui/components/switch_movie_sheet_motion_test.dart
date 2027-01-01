import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import 'switch_movie_sheet_harness.dart';

final _sheet = find.byType(SwitchMovieSheet);
final _halfSheet = AppMotion.sheet ~/ 2;

// An animation is done only once its time has passed its duration.
final _pastSheet = AppMotion.sheet + const Duration(milliseconds: 1);

double _sheetTop(WidgetTester tester) => tester.getTopLeft(_sheet).dy;

double _scrimAlpha(WidgetTester tester) =>
    tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color!.a;

Future<SwitchMovieSheetHost> _openedHost(WidgetTester tester) async {
  final host = SwitchMovieSheetHost();
  await host.pump(tester);
  await host.open(tester);
  return host;
}

Future<void> _expectGoneAfterSheet(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(_halfSheet);
  expect(_sheet, findsOneWidget);
  await tester.pump(_pastSheet - _halfSheet);
  await tester.pump();
  expect(_sheet, findsNothing);
}

void main() {
  testWidgets('AC-4a: the sheet slides up and the scrim fades in over '
      'sheet', (tester) async {
    final host = SwitchMovieSheetHost();
    await host.pump(tester);
    final screenBottom = tester.view.physicalSize.height;

    await tester.tap(find.text(openSheetLabel));
    await tester.pump();
    await tester.pump(_halfSheet);
    final midwayTop = _sheetTop(tester);
    final midwayScrim = _scrimAlpha(tester);
    // Material's own sheet would be up by now; this one takes sheet.
    final lateDelay = const Duration(milliseconds: 260) - _halfSheet;
    await tester.pump(lateDelay);
    final lateTop = _sheetTop(tester);

    await tester.pump(_pastSheet - _halfSheet - lateDelay);
    final restingTop = _sheetTop(tester);
    expect(midwayTop, inExclusiveRange(restingTop, screenBottom));
    expect(lateTop, greaterThan(restingTop));
    expect(midwayScrim, inExclusiveRange(0, AppLook.standard.surface.scrim.a));
    expect(
      _scrimAlpha(tester),
      closeTo(AppLook.standard.surface.scrim.a, 1e-9),
    );
    await tester.pumpAndSettle();
    expect(_sheetTop(tester), restingTop);
  });

  testWidgets('AC-4b: a scrim tap closes the sheet over sheet', (tester) async {
    final host = await _openedHost(tester);

    await tester.tapAt(const Offset(10, 10));

    await _expectGoneAfterSheet(tester);
    expect(host.answers, [false]);
  });

  testWidgets('AC-4b: choosing a movie closes the sheet over sheet and '
      'switches once', (tester) async {
    final host = await _openedHost(tester);

    await tester.tap(switchButton);

    await _expectGoneAfterSheet(tester);
    expect(host.answers, [true]);
  });

  testWidgets('AC-4b, AC-4d: a long swipe down dismisses the sheet', (
    tester,
  ) async {
    final host = await _openedHost(tester);

    await tester.timedDrag(
      find.text(SwitchMovieSheet.heading),
      Offset(0, tester.getSize(_sheet).height),
      const Duration(seconds: 1),
    );
    await tester.pump(_pastSheet);
    await tester.pump();

    expect(_sheet, findsNothing);
    expect(host.answers, [false]);
  });

  testWidgets('AC-4d: a short swipe down springs the sheet back', (
    tester,
  ) async {
    final host = await _openedHost(tester);
    final restingTop = _sheetTop(tester);

    await tester.timedDrag(
      find.text(SwitchMovieSheet.heading),
      const Offset(0, 40),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();

    expect(_sheetTop(tester), restingTop);
    expect(host.answers, isEmpty);
  });

  testWidgets('AC-4c: two quick taps mid-animation choose once', (
    tester,
  ) async {
    final host = SwitchMovieSheetHost();
    await host.pump(tester);
    await tester.tap(find.text(openSheetLabel));
    await tester.pump();
    await tester.pump(AppMotion.sheet * 0.9);

    await tester.tap(switchButton, warnIfMissed: false);
    await tester.tap(switchButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(host.answers, [true]);
    expect(find.text(openSheetLabel), findsOneWidget);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-5d: with $name the sheet is fully up, and then gone, in '
        'one frame', (tester) async {
      useReduceMotionSetting(tester, setting);
      final host = SwitchMovieSheetHost();
      await host.pump(tester);

      await tester.tap(find.text(openSheetLabel));
      await tester.pump();
      expect(
        _scrimAlpha(tester),
        closeTo(AppLook.standard.surface.scrim.a, 1e-9),
      );
      final firstTop = _sheetTop(tester);
      await tester.pumpAndSettle();
      expect(_sheetTop(tester), firstTop);

      await tester.tap(keepButton);
      await tester.pump();
      expect(_sheet, findsNothing);
    });
  }
}
