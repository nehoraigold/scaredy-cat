import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../find_glyph.dart';
import '../pressed_fill_probe.dart';
import '../record_platform_messages.dart';
import 'component_harness.dart';

const _label = 'Start movie';
final _button = find.bySubtype<FilledButton>();

Size _buttonSize(WidgetTester tester) => tester.getSize(_button);

ButtonStyle _style(WidgetTester tester) =>
    tester.widget<FilledButton>(_button).style!;

void main() {
  testWidgets('AC-1: shows the label in a FilledButton with no icon', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      PrimaryActionButton(label: _label, onPressed: () {}),
    );

    expect(find.text(_label), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
    expect(find.byType(GlyphIcon), findsNothing);
  });

  testWidgets('AC-2: a tap runs the callback exactly once', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      PrimaryActionButton(label: _label, onPressed: () => taps++),
    );

    await tester.tap(_button);

    expect(taps, 1);
  });

  testWidgets('#217 AC-34: the play glyph is 20 dp, white, 10 dp before the '
      'label', (tester) async {
    await pumpComponent(
      tester,
      PrimaryActionButton(
        label: _label,
        glyph: AppGlyph.play,
        onPressed: () {},
      ),
    );

    final glyph = findGlyph(AppGlyph.play);
    final scheme = appTheme(tester, _button).colorScheme;
    expect(tester.getSize(glyph), const Size.square(AppSizes.buttonIcon));
    expect(tester.widget<GlyphIcon>(glyph).color, scheme.onPrimary);
    expect(
      tester.getTopLeft(find.text(_label)).dx - tester.getTopRight(glyph).dx,
      AppSpacing.buttonIconGap,
    );
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('AC-4, #217 AC-34: fills the parent width, at least 58 dp '
      'high', (tester) async {
    await pumpComponent(
      tester,
      PrimaryActionButton(label: _label, onPressed: () {}),
    );

    expect(_buttonSize(tester).width, phoneWidth);
    expect(_buttonSize(tester).height, AppSizes.actionButton);
    expect(AppSizes.actionButton, 58);
  });

  testWidgets('#217 AC-34: a white 18/w700 label on a capsule whose fill '
      'lets the gradient show', (tester) async {
    await pumpComponent(
      tester,
      PrimaryActionButton(label: _label, onPressed: () {}),
    );
    final theme = appTheme(tester, _button);
    final style = _style(tester);

    expect(style.backgroundColor!.resolve({}), Colors.transparent);
    expect(style.foregroundColor!.resolve({}), theme.colorScheme.onPrimary);
    expect(theme.colorScheme.onPrimary, const Color(0xFFFFFFFF));
    final label = style.textStyle!.resolve({})!;
    expect(label, AppContentTypography.buttonLabel(theme));
    expect(label.fontFamily, theme.textTheme.bodyLarge!.fontFamily);
    expect(label.letterSpacing, 0);
    expect(AppContentTypography.button.fontSize, 18);
    expect(AppContentTypography.button.fontWeight, FontWeight.w700);
    expect(
      style.shape!.resolve({}),
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.capsule),
      ),
    );
  });

  testWidgets('#217 AC-34: the press overlay shows and the tap is silent', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      PrimaryActionButton(label: _label, onPressed: () {}),
    );
    final calls = recordPlatformCalls(tester);

    final press = await tester.startGesture(tester.getCenter(_button));
    await tester.pumpAndSettle();
    final pressed = paintedFillColor(tester, pressedFillIn(_button));
    expect(pressed, AppSurfaceColors.primaryPressed);
    expect(pressed.a, greaterThan(0));
    await press.up();
    await tester.pumpAndSettle();

    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
  });

  testWidgets('AC-7: is an enabled button named by its label', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      PrimaryActionButton(label: _label, onPressed: () {}),
    );

    expect(
      tester.getSemantics(_button),
      isSemantics(label: _label, isButton: true, isEnabled: true),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });
}
