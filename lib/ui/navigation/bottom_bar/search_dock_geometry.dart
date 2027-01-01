import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Where each part of the bottom bar's row is at one moment between search
/// closed and open. Positions are from the row's start edge, in dp.
///
/// The magnifying glass leads: the field unrolls behind it, and the field
/// pushes the tab bar away.
final class SearchDockGeometry {
  const SearchDockGeometry({
    required this.width,
    required this.glyphInset,
    required this.progress,
  });

  /// The row's width, inside the margins at the screen's sides.
  final double width;

  /// From the field's start to its magnifying glass.
  final double glyphInset;

  /// From closed (0) to open (1).
  final double progress;

  double get buttonStart => width - AppSizes.dock;

  /// The width of the closed tab bar and of the open field.
  double get restingWidth => buttonStart - AppSpacing.dockGap;

  double get glyphStart => lerpDouble(
    width - (AppSizes.dock + AppSizes.dockIcon) / 2,
    glyphInset,
    progress,
  )!;

  double get fieldStart => min(glyphStart - glyphInset, restingWidth);

  double get fieldWidth => restingWidth - fieldStart;

  // The gap opens with the field, so the closed tab bar has its full width.
  double get tabBarWidth =>
      max(0, fieldStart - min(AppSpacing.dockGap, fieldWidth));
}
