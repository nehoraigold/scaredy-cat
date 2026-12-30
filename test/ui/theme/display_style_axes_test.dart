import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_glass_typography.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';
import 'package:scaredy_cat/ui/theme/app_timer_typography.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

Map<String, TextStyle?> _displayStyles(TextTheme text) => {
  'displaySmall': text.displaySmall,
  'headlineLarge': text.headlineLarge,
  'headlineSmall': text.headlineSmall,
  'titleMedium': text.titleMedium,
  'statusTitle': AppTypography.statusTitle,
  'statNumber': AppTypography.statNumber,
  'sheetHeading': AppTypography.sheetHeading,
  'countdown': AppTypography.countdown,
  'countdownLong': AppTypography.countdownLong,
  'countdownCompact': AppTypography.countdownCompact,
};

Map<String, TextStyle?> _systemStyles(ThemeData theme) => {
  'titleLarge': theme.textTheme.titleLarge,
  'bodyLarge': theme.textTheme.bodyLarge,
  'labelLarge': theme.textTheme.labelLarge,
  'muted': AppTypography.muted(theme),
  'label': AppTypography.label(theme),
  'detailLine': AppContentTypography.detailLine,
  'rowTitle': AppContentTypography.rowTitle,
  'rowDetail': AppContentTypography.rowDetail,
  'scareTime': AppContentTypography.scareTime,
  'scareType': AppContentTypography.scareType,
  'hint': AppContentTypography.hint,
  'sheetBody': AppContentTypography.sheetBody,
  'statusDetail': AppContentTypography.statusDetail,
  'timerLabel': AppTimerTypography.timerLabel,
  'elapsed': AppTimerTypography.elapsed,
  'scareDescription': AppTimerTypography.scareDescription,
  'adjustLabel': AppContentTypography.adjustLabel,
  'button': AppContentTypography.button,
  'tabLabel': AppGlassTypography.tabLabel,
  'tabLabelSelected': AppGlassTypography.tabLabelSelected,
  'nowPlayingLabel': AppGlassTypography.nowPlayingLabel,
  'nowPlayingTitle': AppGlassTypography.nowPlayingTitle,
  'searchInput': AppGlassTypography.searchInput,
};

/// The axes a display style must carry, derived from its own size and
/// weight so a later size change can't leave the expectation stale.
List<FontVariation> _expectedAxes(TextStyle style) => [
  FontVariation.opticalSize(style.fontSize!.clamp(12, 96).toDouble()),
  FontVariation.weight(style.fontWeight!.value.toDouble()),
];

void _expectDisplayAxes(Map<String, TextStyle?> styles) {
  styles.forEach((role, style) {
    expect(style?.fontFamily, AppTypography.displayFamily, reason: role);
    expect(style!.fontVariations, _expectedAxes(style), reason: role);
  });
}

void main() {
  test('#245 AC-3: every display style carries opsz and wght from its own '
      'size and weight', () {
    _expectDisplayAxes(_displayStyles(AppTypography.textTheme));
  });

  test('#245 AC-4: system-font styles have no axes and no display family', () {
    _systemStyles(AppTheme.build()).forEach((role, style) {
      expect(style?.fontVariations, isNull, reason: role);
      expect(
        style?.fontFamily,
        isNot(AppTypography.displayFamily),
        reason: role,
      );
    });
  });

  test('#245 AC-6: copyWith(color:) keeps the axes', () {
    _displayStyles(AppTypography.textTheme).forEach((role, style) {
      final colored = style!.copyWith(color: const Color(0xFFFF0000));

      expect(colored.fontVariations, style.fontVariations, reason: role);
    });
  });

  test('#245 AC-16: the built theme\'s display slots carry the axes', () {
    final theme = AppTheme.build();

    _expectDisplayAxes(_displayStyles(theme.textTheme));
    expect(
      AppTypography.sectionHeading(theme).fontVariations,
      _expectedAxes(theme.textTheme.titleMedium!),
    );
  });

  testWidgets('#245 E-6: opsz ignores the text scale', (tester) async {
    Future<List<FontVariation>?> drawnAxes(double scale) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text('1:23:45', style: AppTypography.countdownLong),
          ),
        ),
      );
      return tester
          .widget<RichText>(find.byType(RichText))
          .text
          .style!
          .fontVariations;
    }

    expect(await drawnAxes(2), await drawnAxes(1));
    expect(await drawnAxes(2), _expectedAxes(AppTypography.countdownLong));
  });
}
