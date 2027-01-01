import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tint.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/theme/app_glass_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The glass capsule field that filters the movie list by title. It takes
/// focus as soon as it shows, so the keyboard opens with it.
class MovieSearchField extends StatelessWidget {
  const MovieSearchField({required this.onChanged, super.key});

  static const hint = 'Search movies';

  static final _capsule = BorderRadius.circular(AppRadius.capsule);

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final edge = GlassTint.plain.edgeIn(AppLook.of(context)).width;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.dock),
      child: GlassSurface(
        borderRadius: _capsule,
        child: Padding(
          // Inside the edge, as CSS pads inside a border.
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.searchFieldPadding + edge,
          ),
          child: Row(
            spacing: AppSpacing.searchFieldGap,
            children: [
              GlyphIcon(AppGlyph.search, color: scheme.onSurface),
              Expanded(child: _field(scheme)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(ColorScheme scheme) => TextField(
    autofocus: true,
    onChanged: onChanged,
    style: AppGlassTypography.searchInput.copyWith(color: scheme.onSurface),
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: AppGlassTypography.searchInput.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      border: InputBorder.none,
      isCollapsed: true,
    ),
  );
}
