import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_capsule_button.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A plain glass capsule that moves playback by [offset]. Both its label
/// (`−30 s`) and what screen readers say (`Back 30 seconds`) come from
/// [offset]. Its height is a minimum, so it grows with large text.
class AdjustTimeButton extends StatelessWidget {
  const AdjustTimeButton({
    required this.offset,
    required this.onPressed,
    this.labelInset = AppSpacing.sm,
    super.key,
  });

  /// The mockups' minus sign, U+2212, which is as wide as the plus.
  static const _minus = '−';

  final Duration offset;

  /// Null renders the button disabled.
  final VoidCallback? onPressed;

  /// The least space on each side of the label, which scales down to keep it.
  final double labelInset;

  int get _seconds => offset.inSeconds.abs();

  String get label => '${offset.isNegative ? _minus : '+'}$_seconds s';

  String get semanticsLabel =>
      '${offset.isNegative ? 'Back' : 'Forward'} $_seconds seconds';

  @override
  Widget build(BuildContext context) => GlassCapsuleButton(
    label: label,
    semanticsLabel: semanticsLabel,
    onPressed: onPressed,
    constraints: const BoxConstraints(
      minHeight: AppSizes.adjustTimeButtonHeight,
    ),
    labelPadding: EdgeInsets.symmetric(horizontal: labelInset),
  );
}
