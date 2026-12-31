import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/scrolling/bottom_fade.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

final _paint = find.descendant(
  of: find.byType(BottomFade),
  matching: find.byType(DecoratedBox),
);

/// Pumps [fade] over a full-screen button, under [bottomPadding].
Future<void> _pumpFade(
  WidgetTester tester,
  BottomFade fade, {
  double bottomPadding = 0,
  VoidCallback? onTapBelow,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(padding: EdgeInsets.only(bottom: bottomPadding)),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(onTap: onTapBelow),
            fade,
          ],
        ),
      ),
    ),
  );
}

double _height(WidgetTester tester) => tester.getSize(_paint).height;

void main() {
  for (final padding in [0.0, 34.0, 120.0]) {
    testWidgets('#294 AC-9: BottomFade() is bottomFadeHeight under '
        '$padding padding', (tester) async {
      await _pumpFade(tester, const BottomFade(), bottomPadding: padding);

      expect(_height(tester), AppSizes.bottomFadeHeight);
    });

    testWidgets('#294 AC-10: BottomFade.barArea() is $padding tall under '
        '$padding padding', (tester) async {
      await _pumpFade(
        tester,
        const BottomFade.barArea(),
        bottomPadding: padding,
      );

      expect(_height(tester), padding);
      expect(tester.getRect(_paint).bottom, 640);
    });
  }

  testWidgets('#460: BottomFade(height:) is that tall at the bottom edge, '
      'whatever the padding', (tester) async {
    await _pumpFade(tester, const BottomFade(height: 32), bottomPadding: 120);

    expect(tester.getRect(_paint), const Rect.fromLTWH(0, 608, 360, 32));
  });

  for (final (padding, below, height) in const [
    (60.0, 0.0, 60.0),
    (60.0, 50.0, 110.0),
    (60.0, 1000.0, AppSizes.bottomFadeHeight),
    (0.0, -30.0, 0.0),
    (250.0, 1000.0, 250.0),
  ]) {
    testWidgets('#294 review: barArea under $padding padding with $below '
        'below is $height tall', (tester) async {
      await _pumpFade(
        tester,
        BottomFade.barArea(contentBelow: below),
        bottomPadding: padding,
      );

      expect(_height(tester), height);
    });
  }

  testWidgets('#294 AC-11: taps go through the fade', (tester) async {
    var taps = 0;
    await _pumpFade(
      tester,
      const BottomFade.barArea(),
      bottomPadding: 120,
      onTapBelow: () => taps++,
    );

    await tester.tapAt(const Offset(180, 600));

    expect(taps, 1);
  });

  testWidgets('#294 AC-14: with no inset and no bar the fade is 0 tall', (
    tester,
  ) async {
    await _pumpFade(tester, const BottomFade.barArea());

    expect(tester.takeException(), isNull);
    expect(_height(tester), 0);
  });
}
