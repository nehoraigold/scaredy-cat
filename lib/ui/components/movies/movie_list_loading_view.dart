import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/motion/stepping_dots.dart';
import 'package:scaredy_cat/ui/components/status/status_view.dart';
import 'package:scaredy_cat/ui/formatting/text/loading_dots_cycle.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// The cat and "Loading movies" with stepping dots. Screen readers hear the
/// words once; the dots are decoration.
class MovieListLoadingView extends StatelessWidget {
  const MovieListLoadingView({super.key});

  static const message = 'Loading movies';
  static const _dot = '.';

  @override
  Widget build(BuildContext context) => SteppingDots(
    builder: (context, visibleDots) => StatusView(
      leading: const ScaredyCatLogo(
        LogoExpression.peeking,
        size: AppSizes.logoStatus,
      ),
      detail: message,
      detailTrailing: _dots(context, visibleDots),
    ),
  );

  // A hidden dot is see-through rather than removed, so it keeps its width
  // and the words never shift.
  List<InlineSpan> _dots(BuildContext context, int visibleDots) {
    final hidden = Theme.of(context).colorScheme.onSurfaceVariant
        .withValues(alpha: 0);
    return [
      for (var index = 0; index < LoadingDotsCycle.dotCount; index++)
        TextSpan(
          text: _dot,
          style: index < visibleDots ? null : TextStyle(color: hidden),
        ),
    ];
  }
}
