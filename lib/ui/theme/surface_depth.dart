import 'package:material_ui/material_ui.dart';

/// How far a surface stands off the background: the shadow it casts and the
/// light line just inside its top edge (the mockups' CSS `inset 0 1px 0`).
final class SurfaceDepth {
  const SurfaceDepth({required this.shadow, required this.highlight});

  final List<BoxShadow> shadow;
  final Color highlight;
}
