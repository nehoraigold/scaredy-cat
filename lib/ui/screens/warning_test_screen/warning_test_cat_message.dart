import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';
import 'package:scaredy_cat/ui/theme/app_warning_test_layout.dart';
import 'package:scaredy_cat/ui/theme/app_warning_test_typography.dart';

/// A test step told by the cat: the decorative cat in [expression], then a
/// [title] over a [detail], centered.
class WarningTestCatMessage extends StatelessWidget {
  const WarningTestCatMessage({
    required this.expression,
    required this.title,
    required this.detail,
    super.key,
  });

  final LogoExpression expression;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppWarningTestLayout.catTop),
      child: Column(
        spacing: AppSpacing.statusGap,
        children: [
          ScaredyCatLogo(expression, size: AppSizes.logoStatus),
          Column(
            spacing: AppSpacing.statusDetailGap,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.statusTitle.copyWith(
                  color: colors.onSurface,
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppWarningTestLayout.catTextWidth,
                ),
                child: Text(
                  detail,
                  textAlign: TextAlign.center,
                  style: AppWarningTestTypography.detail.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
