import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/silent_tap_target.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tab.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../../fakes/platform_call_recorder.dart';
import '../pressed_fill_probe.dart';
import 'glass_tab_tap_harness.dart';

final _settings = GlassTabTapHarness.tab('Settings');

Future<void> _expectSilentHold(WidgetTester tester) async {
  final press = await tester.startGesture(tester.getCenter(_settings));
  await tester.pump(const Duration(milliseconds: 100));

  expect(pressedFillIn(_settings), findsNothing);
  expect(
    GlassTabTapHarness.inkIn(tester, _settings).highlightColor,
    AppSurfaceColors.noInkHighlight,
  );
  await press.up();
}

void main() {
  late GlassTabTapHarness harness;
  setUp(() => harness = GlassTabTapHarness());

  testWidgets('AC-1: holding a tab paints no ink highlight or pressed fill', (
    tester,
  ) async {
    await harness.pump(tester);
    await _expectSilentHold(tester);
  });

  testWidgets('AC-1b: with reduce motion, a held tab paints no highlight and '
      'nothing keeps animating', (tester) async {
    await harness.pump(tester, reduceMotion: true);
    await _expectSilentHold(tester);

    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('AC-1c: releasing on a tab selects it once', (tester) async {
    await harness.pump(tester);
    await tester.tap(_settings);
    await tester.pumpAndSettle();

    expect(harness.selections, [1]);
    expect(tester.widget<GlassTab>(_settings).isSelected, isTrue);
  });

  testWidgets('AC-1c: releasing after dragging off a tab selects nothing', (
    tester,
  ) async {
    await harness.pump(tester);
    final press = await tester.startGesture(tester.getCenter(_settings));
    await press.moveBy(const Offset(0, -300));
    await press.up();
    await tester.pumpAndSettle();

    expect(harness.selections, isEmpty);
  });

  testWidgets('AC-2: a tab taps only through its SilentTapTarget', (
    tester,
  ) async {
    await harness.pump(tester);

    expect(
      find.descendant(of: _settings, matching: find.byType(SilentTapTarget)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _settings, matching: find.byType(InkWell)),
      findsOneWidget,
    );
    expect(
      GlassTabTapHarness.inkIn(tester, _settings),
      same(silentInkIn(tester, _settings)),
    );
  });

  testWidgets('E-2: rapid taps select once per tap and end on the last', (
    tester,
  ) async {
    await harness.pump(tester);
    for (final label in ['Movies', 'Settings', 'Movies']) {
      await tester.tap(GlassTabTapHarness.tab(label));
      await tester.pump();
    }

    expect(harness.selections, [0, 1, 0]);
    final movies = GlassTabTapHarness.tab('Movies');
    expect(tester.widget<GlassTab>(movies).isSelected, isTrue);
  });

  testWidgets('E-3: each tab is one selectable button with its place', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await harness.pump(tester);

    expect(
      tester.getSemantics(_settings),
      matchesSemantics(
        label: 'Settings\nTab 2 of 2',
        isButton: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    expect(find.bySemanticsLabel(RegExp('^Settings')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('E-4: hover and focus keep the default colors', (tester) async {
    await harness.pump(tester);
    final ink = GlassTabTapHarness.inkIn(tester, _settings);

    expect(ink.hoverColor, isNull);
    expect(ink.focusColor, isNull);
  });

  testWidgets('E-5: a tab tap makes no sound and no haptic', (tester) async {
    final calls = PlatformCallRecorder.start(tester);
    await harness.pump(tester);
    await tester.tap(_settings);
    await tester.pumpAndSettle();

    expect(calls.sounds, 0);
    expect(calls.haptics, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
