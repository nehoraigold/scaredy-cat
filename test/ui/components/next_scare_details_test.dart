import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/timer_visibility.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/next_scare_details.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_timer_typography.dart';

import 'component_harness.dart';

/// Short enough that neither line wraps at 2x in the wide test font.
const _twoLines = 'Door slams\nupstairs';

TimerVisibility _showing({required bool icon, required bool description}) =>
    TimerVisibility(
      showsCountdown: true,
      showsIntensity: icon,
      showsDescription: description,
    );

Future<void> _pump(
  WidgetTester tester, {
  required TimerVisibility visibility,
  String description = _twoLines,
  double textScale = 1,
}) => pumpComponent(
  tester,
  NextScareDetails(
    JumpScare(
      time: Duration.zero,
      description: description,
      type: JumpScareType.minor,
    ),
    visibility: visibility,
  ),
  textScale: textScale,
);

void main() {
  for (final (icon, description) in [
    (true, true),
    (true, false),
    (false, true),
    (false, false),
  ]) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('#108 AC-3: icon $icon and description $description at '
          '${textScale}x: only those are built, and fill the reserved room', (
        tester,
      ) async {
        final visibility = _showing(icon: icon, description: description);
        await _pump(tester, visibility: visibility, textScale: textScale);

        expect(find.byType(GlyphIcon), icon ? findsOneWidget : findsNothing);
        expect(
          find.text(_twoLines),
          description ? findsOneWidget : findsNothing,
        );
        final reserved = NextScareDetails.reservedHeight(
          visibility,
          TextScaler.linear(textScale),
        );
        expect(tester.getSize(find.byType(NextScareDetails)).height, reserved);
        if (!icon && !description) expect(reserved, 0);
      });
    }
  }

  testWidgets('#108: the description is centered, in its own style and color', (
    tester,
  ) async {
    await _pump(tester, visibility: _showing(icon: true, description: true));

    final text = tester.widget<Text>(find.text(_twoLines));
    expect(text.textAlign, TextAlign.center);
    expect(
      text.style,
      AppTimerTypography.scareDescription.copyWith(
        color: AppSurfaceColors.scareDescription,
      ),
    );
  });

  for (final blank in ['', '  \n']) {
    testWidgets('#108 AC-9: a blank description builds no text', (
      tester,
    ) async {
      await _pump(
        tester,
        visibility: _showing(icon: true, description: true),
        description: blank,
      );

      expect(find.byType(Text), findsNothing);
      expect(find.byType(GlyphIcon), findsOneWidget);
    });
  }
}
