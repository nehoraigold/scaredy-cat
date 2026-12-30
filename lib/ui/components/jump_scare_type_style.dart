import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';

/// How a jump scare type looks. Color is never the only difference between
/// two types: a glyph shows beside its [label], or alone when the type has a
/// [standaloneLabel].
final class JumpScareTypeStyle {
  const JumpScareTypeStyle._({
    required this.label,
    required this.glyph,
    required this.color,
    this.standaloneLabel,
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
    standaloneLabel: 'Major scare',
  );
  static final _minor = JumpScareTypeStyle._(
    label: 'Minor',
    glyph: AppGlyph.scareWarning,
    color: (scheme) => scheme.secondary,
    standaloneLabel: 'Minor scare',
  );
  static final _unknown = JumpScareTypeStyle._(
    label: 'Unknown',
    glyph: AppGlyph.scareWarning,
    color: (scheme) => scheme.onSurfaceVariant,
  );

  final String label;
  final AppGlyph glyph;
  final Color Function(ColorScheme scheme) color;

  /// What screen readers say for [glyph] with no [label] beside it. Null when
  /// the glyph needs the label: Unknown differs from Minor only in color.
  final String? standaloneLabel;
}
