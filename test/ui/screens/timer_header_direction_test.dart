import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/motion/end_fade_mask.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_menu_button.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/timer_header.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../components/component_harness.dart';

final _menu = find.byType(EndMovieMenuButton);

Future<void> _pump(WidgetTester tester, TextDirection direction) =>
    pumpComponent(
      tester,
      Directionality(
        textDirection: direction,
        child: SizedBox(
          width: phoneWidth,
          child: TimerHeader(
            title: 'The Haunting',
            maxLines: 2,
            onEndMovie: () {},
          ),
        ),
      ),
    );

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('E-7: in ${direction.name} the capsule grows from the end '
        'and the mask fades the end side', (tester) async {
      await _pump(tester, direction);
      final closed = tester.getRect(_menu);

      await tester.tap(_menu);
      await tester.pumpAndSettle();
      final open = tester.getRect(_menu);

      expect(open.width, AppSizes.endMovieMenuWidth);
      final isRtl = direction == TextDirection.rtl;
      expect(
        isRtl ? open.left : open.right,
        isRtl ? closed.left : closed.right,
      );
      expect(isRtl ? open.left : open.right, isRtl ? 0 : phoneWidth);
      final mask = tester.widget<EndFadeMask>(find.byType(EndFadeMask));
      final gradient = mask.gradientAt(width: 100, progress: 1);
      expect(
        gradient.begin.resolve(direction),
        isRtl ? Alignment.centerRight : Alignment.centerLeft,
      );
      expect(
        gradient.end.resolve(direction),
        isRtl ? Alignment.centerLeft : Alignment.centerRight,
      );
    });
  }
}
