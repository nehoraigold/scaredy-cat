import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';

/// How a jump scare type looks: always a label and an icon, never color alone.
final class JumpScareTypeStyle {
  const JumpScareTypeStyle._({
    required this.label,
    required this.icon,
    required this.color,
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
    icon: Icons.bolt_rounded,
    color: (scheme) => scheme.error,
  );
  static final _minor = JumpScareTypeStyle._(
    label: 'Minor',
    icon: Icons.warning_amber_rounded,
    color: (scheme) => scheme.secondary,
  );
  static final _unknown = JumpScareTypeStyle._(
    label: 'Unknown',
    icon: Icons.help_outline_rounded,
    color: (scheme) => scheme.onSurfaceVariant,
  );

  final String label;
  final IconData icon;
  final Color Function(ColorScheme scheme) color;
}
