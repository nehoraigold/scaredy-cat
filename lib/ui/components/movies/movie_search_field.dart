import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/fixed_width_content.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tint.dart';
import 'package:scaredy_cat/ui/theme/app_glass_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The glass capsule field that filters the movie list by title. It takes
/// focus as soon as it shows, so the keyboard opens with it.
///
/// It leaves room for its magnifying glass but doesn't draw it, because that
/// one moves in from the search button.
class MovieSearchField extends StatelessWidget {
  const MovieSearchField({
    required this.onChanged,
    this.contentWidth,
    this.textOpacity = 1,
    super.key,
  });

  static const hint = 'Search movies';

  static final _capsule = BorderRadius.circular(AppRadius.capsule);

  final ValueChanged<String> onChanged;

  /// How wide the content is laid out, from the field's start; the field clips
  /// what doesn't fit. Null for as wide as the field.
  final double? contentWidth;

  /// How visible the hint or typed text is.
  final double textOpacity;

  /// From the field's start to its magnifying glass: inside the edge, as CSS
  /// pads inside a border.
  static double glyphInsetIn(AppLook look) =>
      AppSpacing.searchFieldPadding + GlassTint.plain.edgeIn(look).width;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppSizes.dock),
    child: GlassSurface(
      borderRadius: _capsule,
      child: FixedWidthContent(
        width: contentWidth,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: glyphInsetIn(AppLook.of(context)),
          ),
          child: _content(Theme.of(context).colorScheme),
        ),
      ),
    ),
  );

  Widget _content(ColorScheme scheme) => Row(
    spacing: AppSpacing.searchFieldGap,
    children: [
      const SizedBox.square(dimension: AppSizes.dockIcon),
      Expanded(
        child: Opacity(
          opacity: textOpacity,
          alwaysIncludeSemantics: true,
          child: _field(scheme),
        ),
      ),
    ],
  );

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
