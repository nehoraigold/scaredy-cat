import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

void main() {
  test('#104 AC-5: every type has its own label', () {
    final styles = JumpScareType.values.map(JumpScareTypeStyle.of).toList();

    expect(JumpScareTypeStyle.of(JumpScareType.major).label, 'Major');
    expect(JumpScareTypeStyle.of(JumpScareType.minor).label, 'Minor');
    expect(JumpScareTypeStyle.of(JumpScareType.unknown).label, 'Unknown');
    expect(
      styles.map((style) => style.label).toSet(),
      hasLength(styles.length),
    );
  });

  test('#108 AC-2: major has its own glyph, and only minor and major have a '
      'spoken label', () {
    final scheme = AppLook.standard.colorScheme;
    for (final (type, glyph, color, label) in [
      (
        JumpScareType.minor,
        AppGlyph.scareWarning,
        scheme.secondary,
        'Minor scare',
      ),
      (
        JumpScareType.major,
        AppGlyph.scareWarningMajor,
        scheme.error,
        'Major scare',
      ),
      (
        JumpScareType.unknown,
        AppGlyph.scareWarning,
        scheme.onSurfaceVariant,
        null,
      ),
    ]) {
      final style = JumpScareTypeStyle.of(type);
      expect(style.glyph, glyph);
      expect(style.color(scheme), color);
      expect(style.spokenLabel, label);
    }
  });

  test('#108: no two types with a spoken label share a glyph', () {
    final glyphs = [
      for (final type in JumpScareType.values)
        if (JumpScareTypeStyle.of(type) case JumpScareTypeStyle(
          spokenLabel: _?,
          :final glyph,
        ))
          glyph,
    ];

    expect(glyphs.toSet(), hasLength(glyphs.length));
  });

  test('#108: the major glyph is filled, with the "!" cut out of it', () {
    final path = AppGlyph.scareWarningMajor.path;

    expect(path.contains(const Offset(7, 17)), isTrue);
    expect(path.contains(const Offset(12, 12)), isFalse, reason: 'the bar');
    expect(path.contains(const Offset(12, 17.1)), isFalse, reason: 'the dot');
  });

  test('#104 AC-6, #199 AC-11: colors come from the color scheme roles', () {
    final scheme = AppLook.standard.colorScheme;
    Color colorOf(JumpScareType type) =>
        JumpScareTypeStyle.of(type).color(scheme);

    expect(colorOf(JumpScareType.major), scheme.error);
    expect(colorOf(JumpScareType.minor), scheme.secondary);
    expect(colorOf(JumpScareType.unknown), scheme.onSurfaceVariant);
  });
}
