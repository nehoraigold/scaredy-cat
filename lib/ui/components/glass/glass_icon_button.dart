import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// A round glass button with one white glyph, [dimension] across: as tall as
/// the tab bar beside it by default.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    required this.glyph,
    required this.semanticLabel,
    required this.onPressed,
    this.dimension = AppSizes.dock,
    this.semanticHint,
    this.glyphOpacity = 1,
    super.key,
  });

  static final _round = BorderRadius.circular(AppRadius.capsule);

  final AppGlyph glyph;
  final String semanticLabel;
  final VoidCallback onPressed;
  final double dimension;

  /// Read after the label, such as where the button takes the user.
  final String? semanticHint;

  /// How visible the glyph is. The glass under it stays as it is.
  final double glyphOpacity;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semanticLabel,
    hint: semanticHint,
    onTap: onPressed,
    excludeSemantics: true,
    child: SizedBox.square(
      dimension: dimension,
      child: GlassSurface(
        borderRadius: _round,
        onTap: onPressed,
        child: Center(
          child: GlyphIcon(
            glyph,
            color: _faded(Theme.of(context).colorScheme.onSurface),
          ),
        ),
      ),
    ),
  );

  Color _faded(Color color) => color.withValues(alpha: color.a * glyphOpacity);
}
