import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/formatting/walkthrough/walkthrough_words.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// The layout of every walkthrough step: an optional [cat], the [step]'s
/// title and detail, then its [content]. Screen readers hear each of them on
/// its own, in that order.
class WalkthroughStepLayout extends StatelessWidget {
  const WalkthroughStepLayout({
    required this.step,
    required this.content,
    this.cat,
    super.key,
  });

  final WalkthroughStep step;
  final LogoExpression? cat;

  /// Each item brings its own gap above.
  final List<Widget> content;

  static const _gap = EdgeInsets.only(top: AppSpacing.statusGap);
  static const _detailGap = EdgeInsets.only(top: AppSpacing.statusDetailGap);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?_cat(),
        Padding(padding: _gap, child: _title(colors)),
        Padding(padding: _detailGap, child: _detail(colors)),
        for (final item in content) Semantics(container: true, child: item),
      ],
    );
  }

  Widget? _cat() => switch (cat) {
    final LogoExpression cat => Padding(
      padding: _gap,
      child: Center(child: ScaredyCatLogo(cat, size: AppSizes.logoStatus)),
    ),
    null => null,
  };

  Widget _title(ColorScheme colors) => Semantics(
    container: true,
    header: true,
    child: Text(
      WalkthroughWords.title(step),
      textAlign: TextAlign.center,
      style: AppTypography.statusTitle.copyWith(color: colors.onSurface),
    ),
  );

  Widget _detail(ColorScheme colors) => Semantics(
    container: true,
    child: Text(
      WalkthroughWords.detail(step),
      textAlign: TextAlign.center,
      style: AppContentTypography.statusDetail.copyWith(
        color: colors.onSurfaceVariant,
      ),
    ),
  );
}
