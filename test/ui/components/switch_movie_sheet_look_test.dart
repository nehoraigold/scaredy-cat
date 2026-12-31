import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/raised_surface.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import 'component_harness.dart';
import 'switch_movie_sheet_harness.dart';

const _phone = Size(phoneWidth, 640);
const _shortPhone = Size(phoneWidth, 480);

/// The sheet's own surface, outside the primary button's.
final _surface = find
    .descendant(
      of: find.byType(SwitchMovieSheet),
      matching: find.byType(RaisedSurface),
    )
    .first;

Future<SwitchMovieSheetHost> _open(
  WidgetTester tester, {
  Size surface = _phone,
  double textScale = 1,
}) async {
  final host = SwitchMovieSheetHost();
  await host.pump(tester, surface: surface, textScale: textScale);
  await host.open(tester);
  return host;
}

void main() {
  testWidgets('AC-31: the sheet floats 8 dp from the sides and bottom with '
      'radius 38 over the scrim, and Material draws no shape', (tester) async {
    await _open(tester);

    final rect = tester.getRect(_surface);
    expect(rect.left, 8);
    expect(rect.right, phoneWidth - 8);
    expect(rect.bottom, _phone.height - 8);
    final raised = tester.widget<RaisedSurface>(_surface);
    expect(raised.borderRadius, BorderRadius.circular(38));
    expect(raised.gradient, AppGradients.sheet);
    expect(raised.depth, AppElevation.sheet);
    final barriers = tester.widgetList<ModalBarrier>(find.byType(ModalBarrier));
    expect(barriers.map((barrier) => barrier.color), [
      null,
      AppSurfaceColors.scrim,
    ]);
    final sheet = tester.widget<BottomSheet>(find.byType(BottomSheet));
    expect(sheet.shape, isNull);
    expect(sheet.backgroundColor, AppSurfaceColors.sheetFill);
  });

  testWidgets('AC-31: at 2x text on a short phone the content scrolls and '
      'both buttons stay reachable', (tester) async {
    final host = await _open(tester, surface: _shortPhone, textScale: 2);

    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(switchButton, 100);
    await tester.tap(switchButton);
    await tester.pumpAndSettle();

    expect(host.answers, [true]);
  });

  testWidgets('AC-43: with a home indicator inset the sheet stays 8 dp from '
      'the edge and its buttons end 24 dp inside it', (tester) async {
    tester.view.padding = const FakeViewPadding(bottom: 34);
    await _open(tester);

    final surface = tester.getRect(_surface);
    expect(surface.bottom, _phone.height - 8);
    expect(tester.getRect(switchButton).bottom, surface.bottom - 24);
  });

  testWidgets('AC-32: a double tap on Keep closes the sheet once and leaves '
      'the screen under it', (tester) async {
    final host = await _open(tester);

    await tester.tap(keepButton);
    await tester.tap(keepButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(host.answers, [false]);
    expect(find.text(openSheetLabel), findsOneWidget);
  });

  testWidgets('AC-33: with reduced motion the sheet closes at once', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _open(tester);

    await tester.tap(keepButton);
    await tester.pump();
    await tester.pump();

    expect(find.byType(SwitchMovieSheet), findsNothing);
  });

  testWidgets('AC-30: a scrim tap closes the sheet with false', (tester) async {
    final host = await _open(tester);

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    expect(host.answers, [false]);
    expect(find.byType(SwitchMovieSheet), findsNothing);
  });
}
