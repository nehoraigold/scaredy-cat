import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_surface.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// The glass capsule field that filters the movie list by title. It takes
/// focus as soon as it shows, so the keyboard opens with it.
class MovieSearchField extends StatelessWidget {
  const MovieSearchField({required this.onChanged, super.key});

  static const hint = 'Search movies';

  static final _capsule = BorderRadius.circular(AppRadius.capsule);

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.dock),
      child: GlassSurface(
        borderRadius: _capsule,
        // A row, not a Center, so the field stays as short as its text.
        child: Row(children: [Expanded(child: _field(theme))]),
      ),
    );
  }

  Widget _field(ThemeData theme) => TextField(
    autofocus: true,
    onChanged: onChanged,
    style: theme.textTheme.bodyLarge,
    textInputAction: TextInputAction.search,
    textAlignVertical: TextAlignVertical.center,
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: AppTypography.muted(theme),
      border: InputBorder.none,
      prefixIcon: Icon(
        Icons.search_rounded,
        size: AppSizes.dockIcon,
        color: theme.colorScheme.secondary,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    ),
  );
}
