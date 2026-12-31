import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/timer/next_scare_details.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_timer_typography.dart';

import 'component_harness.dart';

const _doorSlams = 'Door slams';

void main() {
  testWidgets('#108: the description has its own style and color, centered, '
      'with xs above and below', (tester) async {
    await pumpComponent(tester, const NextScareDetails(_doorSlams));

    final description = tester.widget<Text>(find.text(_doorSlams));
    expect(description.textAlign, TextAlign.center);
    expect(
      description.style,
      AppTimerTypography.scareDescription.copyWith(
        color: AppSurfaceColors.scareDescription,
      ),
    );
    final details = tester.getRect(find.byType(NextScareDetails));
    final text = tester.getRect(find.text(_doorSlams));
    expect(text.top - details.top, AppSpacing.xs);
    expect(details.bottom - text.bottom, AppSpacing.xs);
  });

  for (final textScale in [1.0, 1.15, 1.3, 2.0]) {
    testWidgets('#460 AC-14: at ${textScale}x a 2-line description fits the '
        'height kept for it, rounded up', (tester) async {
      await pumpComponent(
        tester,
        const NextScareDetails('Door slams\nupstairs'),
        textScale: textScale,
      );

      final kept = NextScareDetails.heightKept(TextScaler.linear(textScale));
      final height = tester.getSize(find.byType(NextScareDetails)).height;
      expect(height, lessThanOrEqualTo(kept.ceilToDouble()));
      expect(height, greaterThan(kept - 2), reason: 'room for just 2 lines');
    });
  }
}
