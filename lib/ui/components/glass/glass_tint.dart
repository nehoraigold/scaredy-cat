import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

/// The two tints of glass: a see-through gradient over the blur, an opaque
/// twin for when the blur is off, and an edge.
enum GlassTint {
  /// The tab bar, the round glass buttons and the search field.
  plain,

  /// The brighter violet of the now-playing bar, so it stands apart from the
  /// movie list behind it.
  accent;

  Gradient gradientIn(AppLook look) => switch (this) {
    plain => look.gradients.glass,
    accent => look.gradients.glassAccent,
  };

  Gradient solidGradientIn(AppLook look) => switch (this) {
    plain => look.gradients.glassSolid,
    accent => look.gradients.glassAccentSolid,
  };

  BorderSide edgeIn(AppLook look) => switch (this) {
    plain => look.elevation.glassEdge,
    accent => look.elevation.glassAccentEdge,
  };
}
