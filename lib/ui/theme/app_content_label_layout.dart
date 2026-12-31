import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The spacing of a movie's content label tags. Apart from `AppSpacing` only
/// to keep that file within the size limit.
abstract final class AppContentLabelLayout {
  /// Inside a tag: its sides, and its top and bottom.
  static const double tagSide = 10;
  static const double tagVertical = AppSpacing.xs;

  /// Between the movie's details and the tags.
  static const double top = AppSpacing.sm;

  /// Between tags, and between their rows.
  static const double gap = AppSpacing.sm;
}
