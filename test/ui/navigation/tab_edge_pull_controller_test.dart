import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_slide_controller.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'tab_edge_pull_harness.dart';

const _width = 400.0;

void main() {
  /// A controller over two tabs, at rest on the first.
  TabSlideController create(WidgetTester tester) {
    final slide = TabSlideController(
      vsync: tester,
      count: 2,
      slideDuration: () => AppMotion.move,
    );
    addTearDown(slide.dispose);
    return slide;
  }

  testWidgets('AC-4: a new controller is at rest on the first tab', (
    tester,
  ) async {
    final slide = create(tester);

    expect(slide.position.value, 0);
    expect(slide.pagesPosition.value, 0);
  });

  for (final (index, past) in [(0, -1), (1, 1)]) {
    testWidgets('AC-4: pulled past tab $index, only the pages position leaves '
        'the tabs, and listeners hear nothing', (tester) async {
      final slide = create(tester)..slideTo(index);
      await tester.pumpAndSettle();
      var heard = 0;
      slide
        ..addListener(() => heard++)
        ..startDrag(pageWidth: _width)
        ..dragBy(past * 200, pageWidth: _width);

      expect(slide.position.value, index);
      expect(
        (slide.pagesPosition.value - index) * _width,
        isOffset(past * pullFor(200)),
      );

      slide.release(0);
      await tester.pump();
      await tester.pump(AppMotion.move ~/ 2);
      expect(slide.position.value, index);
      await tester.pumpAndSettle();
      expect(slide.pagesPosition.value, index);
      expect(heard, 0);
    });
  }
}
