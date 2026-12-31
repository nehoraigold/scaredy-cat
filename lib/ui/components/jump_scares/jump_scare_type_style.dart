import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';

/// How a jump scare type looks: always a label beside its glyph, never color
/// alone.
final class JumpScareTypeStyle {
  const JumpScareTypeStyle._({
    required this.label,
    required this.glyph,
    required this.color,
    this.spokenLabel,
  });

  /// The one place that maps a type to its look, so a new type fails to
  /// compile here instead of falling through somewhere else.
  factory JumpScareTypeStyle.of(JumpScareType type) => switch (type) {
    JumpScareType.major => _major,
    JumpScareType.minor => _minor,
    JumpScareType.unknown => _unknown,
  };

  static final _major = JumpScareTypeStyle._(
    label: 'Major',
    glyph: AppGlyph.scareWarningMajor,
    color: (scheme) => scheme.error,
    spokenLabel: 'Major scare',
  );
  static final _minor = JumpScareTypeStyle._(
    label: 'Minor',
    glyph: AppGlyph.scareWarning,
    color: (scheme) => scheme.secondary,
    spokenLabel: 'Minor scare',
  );
  static final _unknown = JumpScareTypeStyle._(
    label: 'Unknown',
    glyph: AppGlyph.scareWarning,
    color: (scheme) => scheme.onSurfaceVariant,
  );

  final String label;
  final AppGlyph glyph;
  final Color Function(ColorScheme scheme) color;

  /// What screen readers say outside a list of jump scares, where [label]
  /// alone wouldn't say what is minor or major. Null for Unknown, which says
  /// nothing about the scare and so shows only in the list.
  final String? spokenLabel;
}
