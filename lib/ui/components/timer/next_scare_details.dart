import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';
import 'package:scaredy_cat/ui/theme/app_timer_typography.dart';

/// The next jump scare's description, under the timer ring.
class NextScareDetails extends StatelessWidget {
  const NextScareDetails(this.description, {super.key});

  final String description;

  static const _style = AppTimerTypography.scareDescription;
  static const _padding = EdgeInsets.symmetric(vertical: AppSpacing.xs);

  /// The height of a description of [AppTimerLayout.descriptionLines] lines,
  /// which the timer keeps free under its ring.
  static double heightKept(TextScaler textScaler) {
    final lineHeight = textScaler.scale(_style.fontSize!) * _style.height!;
    return AppTimerLayout.descriptionLines * lineHeight + _padding.vertical;
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: _padding,
    child: Text(
      description,
      textAlign: TextAlign.center,
      style: _style.copyWith(
        color: AppLook.of(context).surface.scareDescription,
      ),
    ),
  );
}
