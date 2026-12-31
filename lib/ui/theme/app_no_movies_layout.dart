import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The Movies empty state's place on the screen. Apart from `AppSpacing` only
/// to keep that file within the size limit.
abstract final class AppNoMoviesLayout {
  /// From the header to the cat.
  static const double top = 110;

  /// From the header to the title while the keyboard is up, with no cat.
  static const double topKeyboardUp = AppSpacing.lg;
}
