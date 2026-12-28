import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';

/// How a jump scare type looks: always a label beside its glyph, never color
/// alone.
final class JumpScareTypeStyle {
  const JumpScareTypeStyle._({required this.label, required this.color});

  /// The one place that maps a type to its look, so a new type fails to
  /// compile here instead of falling through somewhere else.
  factory JumpScareTypeStyle.of(JumpScareType type) => switch (type) {
    JumpScareType.major => _major,
    JumpScareType.minor => _minor,
    JumpScareType.unknown => _unknown,
  };

  static final _major = JumpScareTypeStyle._(
    label: 'Major',
    color: (scheme) => scheme.error,
  );
  static final _minor = JumpScareTypeStyle._(
    label: 'Minor',
    color: (scheme) => scheme.secondary,
  );
  static final _unknown = JumpScareTypeStyle._(
    label: 'Unknown',
    color: (scheme) => scheme.onSurfaceVariant,
  );

  final String label;
  final Color Function(ColorScheme scheme) color;

  /// The mockups draw only Minor, and undrawn states reuse drawn values, so
  /// every type shares this glyph and the color and label tell them apart.
  AppGlyph get glyph => AppGlyph.scareWarning;
}
