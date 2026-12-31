import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A small centered line under what it explains on the Movie page.
class MovieHintText extends StatelessWidget {
  const MovieHintText(this.text, {required this.color, super.key});

  final String text;
  final Color color;

  static const _padding = EdgeInsets.fromLTRB(
    AppSpacing.hintInset,
    AppSpacing.hintTop,
    AppSpacing.hintInset,
    0,
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: _padding,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: AppContentTypography.hint.copyWith(color: color),
    ),
  );
}
