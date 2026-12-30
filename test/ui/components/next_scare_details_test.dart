import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/timer_visibility.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/next_scare_details.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_timer_typography.dart';

import 'component_harness.dart';

const _doorSlams = 'Door slams';

TimerVisibility _showing({required bool type, required bool description}) =>
    TimerVisibility(
      showsCountdown: true,
      showsIntensity: type,
      showsDescription: description,
    );

Future<void> _pump(
  WidgetTester tester, {
  required TimerVisibility visibility,
  String description = _doorSlams,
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
);

void main() {
  for (final (type, description) in [
    (true, true),
    (true, false),
    (false, true),
    (false, false),
  ]) {
    testWidgets('#108 AC-3: type $type and description $description: only '
        'those are built', (tester) async {
      await _pump(
        tester,
        visibility: _showing(type: type, description: description),
      );

      Matcher shownIf(bool shows) => shows ? findsOneWidget : findsNothing;
      expect(find.byType(GlyphIcon), shownIf(type));
      expect(find.text('Minor'), shownIf(type));
      expect(find.text(_doorSlams), shownIf(description));
      if (!type && !description) {
        expect(tester.getSize(find.byType(NextScareDetails)).height, 0);
      }
    });
  }

  testWidgets('#108: the word is right beside the icon, centered on it, and '
      'the description is a new line right under them', (tester) async {
    await _pump(tester, visibility: _showing(type: true, description: true));

    final icon = tester.getRect(find.byType(GlyphIcon));
    final word = tester.getRect(find.text('Minor'));
    final description = tester.getRect(find.text(_doorSlams));
    expect(word.left - icon.right, AppSpacing.sm);
    expect(word.center.dy, icon.center.dy);
    expect(description.top - icon.bottom, AppSpacing.xs);
    expect(
      icon.expandToInclude(word).center.dx,
      moreOrLessEquals(description.center.dx),
    );
  });

  testWidgets('#108: the word and the description have their own styles and '
      'colors', (tester) async {
    await _pump(tester, visibility: _showing(type: true, description: true));

    final word = tester.widget<Text>(find.text('Minor'));
    final colors = Theme.of(tester.element(find.text('Minor'))).colorScheme;
    expect(
      word.style,
      AppContentTypography.scareTime.copyWith(color: colors.onSurface),
    );
    final description = tester.widget<Text>(find.text(_doorSlams));
    expect(description.textAlign, TextAlign.center);
    expect(
      description.style,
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
        visibility: _showing(type: true, description: true),
        description: blank,
      );

      expect(tester.widget<Text>(find.byType(Text)).data, 'Minor');
      expect(find.byType(GlyphIcon), findsOneWidget);
    });
  }
}
