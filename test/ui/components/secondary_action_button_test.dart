import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/secondary_action_button.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import 'component_harness.dart';

const _label = 'Test vibration';
final _button = find.bySubtype<OutlinedButton>();

ButtonStyle _style(WidgetTester tester) =>
    tester.widget<OutlinedButton>(_button).style!;

void main() {
  testWidgets('shows the label in an OutlinedButton with no icon', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      SecondaryActionButton(label: _label, onPressed: () {}),
    );

    expect(find.text(_label), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('shows the icon next to the label, and a tap runs once', (
    tester,
  ) async {
    var taps = 0;
    await pumpComponent(
      tester,
      SecondaryActionButton(
        label: _label,
        icon: Icons.vibration,
        onPressed: () => taps++,
      ),
    );

    await tester.tap(_button);

    expect(find.byIcon(Icons.vibration), findsOneWidget);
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
