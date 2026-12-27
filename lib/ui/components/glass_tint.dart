import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';

/// The two looks of glass: a see-through gradient over the blur, an opaque
/// twin for when the blur is off, and an edge.
enum GlassTint {
  /// The tab bar, the round glass buttons and the search field.
  plain(AppGradients.glass, AppGradients.glassSolid, AppElevation.glassEdge),

  /// The brighter violet of the now-playing bar, so it stands apart from the
  /// movie list behind it.
  accent(
    AppGradients.glassAccent,
    AppGradients.glassAccentSolid,
    AppElevation.glassAccentEdge,
  );

  const GlassTint(this.gradient, this.solidGradient, this.edge);

  final Gradient gradient;
  final Gradient solidGradient;
  final BorderSide edge;
}
