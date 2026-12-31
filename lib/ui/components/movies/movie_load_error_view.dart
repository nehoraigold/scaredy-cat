import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/status/status_view.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_load_failure_message.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

class MovieLoadErrorView extends StatelessWidget {
  const MovieLoadErrorView(this.failure, {required this.onRetry, super.key});

  final MovieLoadFailure failure;
  final VoidCallback onRetry;

  static const retryLabel = 'Try again';

  @override
  Widget build(BuildContext context) {
    final message = MovieLoadFailureMessage.of(failure);
    return StatusView(
      leading: const ScaredyCatLogo(
        LogoExpression.frustrated,
        size: AppSizes.logoStatus,
      ),
      title: message.title,
      detail: message.detail,
      action: PrimaryActionButton(label: retryLabel, onPressed: onRetry),
    );
  }
}
