import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/theme/app_color_scheme.dart';

void main() {
  test('#104 AC-5: every type has its own label and icon', () {
    final styles = JumpScareType.values.map(JumpScareTypeStyle.of).toList();

    expect(JumpScareTypeStyle.of(JumpScareType.major).label, 'Major');
    expect(JumpScareTypeStyle.of(JumpScareType.minor).label, 'Minor');
    expect(JumpScareTypeStyle.of(JumpScareType.unknown).label, 'Unknown');
    expect(
      styles.map((style) => style.label).toSet(),
      hasLength(styles.length),
    );
    expect(styles.map((style) => style.icon).toSet(), hasLength(styles.length));
  });

  test('#104 AC-5: each type uses the icon from the tech plan', () {
    expect(JumpScareTypeStyle.of(JumpScareType.major).icon, Icons.bolt_rounded);
    expect(
      JumpScareTypeStyle.of(JumpScareType.minor).icon,
      Icons.warning_amber_rounded,
    );
    expect(
      JumpScareTypeStyle.of(JumpScareType.unknown).icon,
      Icons.help_outline_rounded,
    );
  });

  test('#104 AC-6, #199 AC-11: colors come from the color scheme roles', () {
    const scheme = AppColorScheme.dark;
    Color colorOf(JumpScareType type) =>
        JumpScareTypeStyle.of(type).color(scheme);

    expect(colorOf(JumpScareType.major), scheme.error);
    expect(colorOf(JumpScareType.minor), scheme.secondary);
    expect(colorOf(JumpScareType.unknown), scheme.onSurfaceVariant);
  });
}
