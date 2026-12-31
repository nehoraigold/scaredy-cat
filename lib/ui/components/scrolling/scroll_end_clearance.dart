import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The padding a scroll view under the floating bottom bar ends with: the
/// bar area plus the screen edge gap, so its last row ends clear of the bar.
double scrollEndClearance(BuildContext context) =>
    AppSpacing.screenEdge + MediaQuery.paddingOf(context).bottom;
