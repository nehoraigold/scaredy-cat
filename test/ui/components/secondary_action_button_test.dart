import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/secondary_action_size.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../find_glyph.dart';
import 'component_harness.dart';

const _label = 'Test vibration';
final _button = find.bySubtype<OutlinedButton>();

ButtonStyle _style(WidgetTester tester) =>
    tester.widget<OutlinedButton>(_button).style!;

void main() {
  testWidgets('shows the label in an OutlinedButton with no glyph', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      SecondaryActionButton(label: _label, onPressed: () {}),
    );

    expect(find.text(_label), findsOneWidget);
    expect(find.byType(GlyphIcon), findsNothing);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('shows the glyph next to the label, and a tap runs once', (
    tester,
  ) async {
    var taps = 0;
    await pumpComponent(
      tester,
      SecondaryActionButton(
        label: _label,
        glyph: AppGlyph.vibrate,
        onPressed: () => taps++,
      ),
    );

    await tester.tap(_button);

    expect(findGlyph(AppGlyph.vibrate), findsOneWidget);
    expect(taps, 1);
  });

  testWidgets('a null callback renders it disabled', (tester) async {
    await pumpComponent(
      tester,
      const SecondaryActionButton(label: _label, onPressed: null),
    );

    expect(tester.widget<OutlinedButton>(_button).enabled, isFalse);
  });

  testWidgets('#217 AC-37: at 2x text a long label wraps and grows the '
      'button instead of clipping', (tester) async {
    const label = 'Stop and watch this one instead of the current movie';
    await pumpComponent(
      tester,
      SecondaryActionButton(label: label, onPressed: () {}),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    final buttonRect = tester.getRect(_button);
    final textRect = tester.getRect(find.text(label));
    expect(buttonRect.height, greaterThan(AppSizes.actionButton));
    expect(buttonRect.contains(textRect.topLeft), isTrue);
    expect(
      buttonRect.contains(textRect.bottomRight - const Offset(1, 1)),
      isTrue,
    );
  });

  testWidgets('#254 AC-7: standalone is 54 high with a 17/w700 label and a '
      '22 dp glyph 10 from it', (tester) async {
    await pumpComponent(
      tester,
      SecondaryActionButton(
        label: _label,
        glyph: AppGlyph.vibrate,
        size: SecondaryActionSize.standalone,
        onPressed: () {},
      ),
    );
    final label = _style(tester).textStyle?.resolve({});
    final glyph = findGlyph(AppGlyph.vibrate);
    final gap =
        tester.getTopLeft(find.text(_label)).dx - tester.getTopRight(glyph).dx;

    expect(tester.getSize(_button).height, 54);
    expect(label?.fontSize, 17);
    expect(label?.fontWeight, FontWeight.w700);
    expect(tester.getSize(glyph), const Size.square(22));
    expect(gap, 10);
  });

  final heights = {
    SecondaryActionSize.regular: (58.0, 18.0),
    SecondaryActionSize.standalone: (54.0, 17.0),
    SecondaryActionSize.inCard: (48.0, 17.0),
  };
  for (final MapEntry(key: size, value: (height, fontSize))
      in heights.entries) {
    testWidgets('#254 AC-7: ${size.name} is $height high, label $fontSize', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        SecondaryActionButton(label: _label, size: size, onPressed: () {}),
      );
      final shape =
          _style(tester).shape?.resolve({}) as RoundedRectangleBorder?;

      expect(tester.getSize(_button).height, height);
      expect(_style(tester).textStyle?.resolve({})?.fontSize, fontSize);
      expect(shape?.borderRadius, BorderRadius.circular(AppRadius.capsule));
    });
  }

  testWidgets('#254 AC-8: disabled, the glyph dims with the label', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const SecondaryActionButton(
        label: _label,
        glyph: AppGlyph.vibrate,
        size: SecondaryActionSize.standalone,
        onPressed: null,
      ),
    );
    final glyph = tester.widget<GlyphIcon>(findGlyph(AppGlyph.vibrate));
    final label = DefaultTextStyle.of(tester.element(find.text(_label)));

    expect(glyph.color, label.style.color);
    expect(glyph.color, isNot(appTheme(tester, _button).colorScheme.onSurface));
  });

  testWidgets('#217 AC-36: a full-width 58 dp capsule with the lilac fill, '
      'a 1 dp lilac edge and a white 18/w700 label', (tester) async {
    await pumpComponent(
      tester,
      SecondaryActionButton(label: _label, onPressed: () {}),
    );
    final scheme = appTheme(tester, _button).colorScheme;
    final style = _style(tester);
    final shape = style.shape?.resolve({}) as RoundedRectangleBorder?;
    final side = style.side?.resolve({});

    expect(tester.getSize(_button).width, phoneWidth);
    expect(tester.getSize(_button).height, AppSizes.actionButton);
    expect(AppSizes.actionButton, 58);
    expect(style.backgroundColor?.resolve({}), AppSurfaceColors.secondaryFill);
    expect(side?.color, AppSurfaceColors.secondaryEdge);
    expect(side?.width, 1);
    expect(style.foregroundColor?.resolve({}), scheme.onSurface);
    expect(
      style.textStyle?.resolve({}),
      AppContentTypography.buttonLabel(appTheme(tester, _button)),
    );
    expect(style.textStyle?.resolve({})?.fontSize, 18);
    expect(style.textStyle?.resolve({})?.fontWeight, FontWeight.w700);
    expect(shape?.borderRadius, BorderRadius.circular(AppRadius.capsule));
  });
}
