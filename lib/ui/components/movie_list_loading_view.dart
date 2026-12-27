import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/logo_expression.dart';
import 'package:scaredy_cat/ui/components/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/status_view.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

class MovieListLoadingView extends StatelessWidget {
  const MovieListLoadingView({super.key});

  static const message = 'Loading movies...';

  @override
  Widget build(BuildContext context) => const StatusView(
    leading: ScaredyCatLogo(LogoExpression.peeking, size: AppSizes.logoStatus),
    detail: message,
  );
}
