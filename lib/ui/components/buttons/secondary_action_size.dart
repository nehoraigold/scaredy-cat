import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// The secondary button's sizes in the mockups, each a minimum height and
/// its label's type.
enum SecondaryActionSize {
  /// Below a primary action, as on the Switch movie sheet.
  regular(AppSizes.actionButton, AppContentTypography.button),

  /// Inside a status card.
  inCard(AppSizes.secondaryActionInCard, AppContentTypography.secondaryButton);

  const SecondaryActionSize(this.minHeight, this.labelStyle);

  final double minHeight;
  final TextStyle labelStyle;
}
