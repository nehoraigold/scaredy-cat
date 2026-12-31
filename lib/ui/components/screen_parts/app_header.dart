import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_name.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The cat mark and the product name as a heading, in the display style.
/// The name is mixed case, with its accent part in the tertiary color.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  // The name is one word, so at large text it shrinks instead of breaking
  // mid-word.
  @override
  Widget build(BuildContext context) => const Row(
    children: [
      ScaredyCatLogo(LogoExpression.normal, size: AppSizes.logoMark),
      SizedBox(width: AppSpacing.logoGap),
      Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: _AppName(),
        ),
      ),
    ],
  );
}

class _AppName extends StatelessWidget {
  const _AppName();

  // One semantics node, so screen readers say the name once, never its parts.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      label: appName,
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          text: appNameLead,
          children: [
            TextSpan(
              text: appNameAccent,
              style: TextStyle(color: theme.colorScheme.tertiary),
            ),
          ],
        ),
        style: theme.textTheme.displaySmall,
      ),
    );
  }
}
