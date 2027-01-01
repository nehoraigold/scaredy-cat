import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// A [glyph] in the accent color, centered on a rounded tinted tile, at the
/// start of a Settings menu row. Decoration only: the row carries the label.
class GlyphTile extends StatelessWidget {
  const GlyphTile(this.glyph, {super.key});

  final AppGlyph glyph;

  static final _corners = BorderRadius.circular(AppRadius.glyphTile);

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppSizes.glyphTile,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppLook.of(context).surface.glyphTile,
        borderRadius: _corners,
      ),
      child: Center(
        child: GlyphIcon(
          glyph,
          color: Theme.of(context).colorScheme.secondary,
          size: const Size.square(AppSizes.glyphTileIcon),
        ),
      ),
    ),
  );
}
