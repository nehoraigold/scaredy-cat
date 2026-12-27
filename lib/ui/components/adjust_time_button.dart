import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A button that moves playback by [offset]. Both its label (`-30 s`) and
/// what screen readers say (`Back 30 seconds`) come from [offset].
class AdjustTimeButton extends StatelessWidget {
  const AdjustTimeButton({
    required this.offset,
    required this.onPressed,
    super.key,
  });

  final Duration offset;

  /// Null renders the button disabled.
  final VoidCallback? onPressed;

  int get _seconds => offset.inSeconds.abs();

  String get label => '${offset.isNegative ? '-' : '+'}$_seconds s';

  String get semanticsLabel =>
      '${offset.isNegative ? 'Back' : 'Forward'} $_seconds seconds';

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: _style(Theme.of(context)),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(label, semanticsLabel: semanticsLabel, maxLines: 1),
    ),
  );

  ButtonStyle _style(ThemeData theme) => FilledButton.styleFrom(
    backgroundColor: theme.colorScheme.surfaceContainerHighest,
    foregroundColor: theme.colorScheme.onSurface,
    disabledBackgroundColor: theme.colorScheme.surfaceContainer,
    minimumSize: const Size.fromHeight(AppSizes.adjustTimeButtonHeight),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.button),
    ),
    textStyle: theme.textTheme.titleLarge,
  );
}
