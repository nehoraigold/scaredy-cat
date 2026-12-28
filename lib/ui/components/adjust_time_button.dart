import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_surface.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A plain glass capsule that moves playback by [offset]. Both its label
/// (`−30 s`) and what screen readers say (`Back 30 seconds`) come from
/// [offset]. Its height is a minimum, so it grows with large text.
class AdjustTimeButton extends StatelessWidget {
  const AdjustTimeButton({
    required this.offset,
    required this.onPressed,
    super.key,
  });

  static final _capsule = BorderRadius.circular(AppRadius.capsule);

  /// The mockups' minus sign, U+2212, which is as wide as the plus.
  static const _minus = '−';

  final Duration offset;

  /// Null renders the button disabled.
  final VoidCallback? onPressed;

  int get _seconds => offset.inSeconds.abs();

  String get label => '${offset.isNegative ? _minus : '+'}$_seconds s';

  String get semanticsLabel =>
      '${offset.isNegative ? 'Back' : 'Forward'} $_seconds seconds';

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onPressed != null,
    label: semanticsLabel,
    onTap: onPressed,
    excludeSemantics: true,
    child: GlassSurface(
      borderRadius: _capsule,
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSizes.adjustTimeButtonHeight,
        ),
        child: Center(child: _label(Theme.of(context).colorScheme)),
      ),
    ),
  );

  Widget _label(ColorScheme colors) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        maxLines: 1,
        style: AppContentTypography.adjustLabel.copyWith(
          color: onPressed == null ? colors.onSurfaceVariant : colors.onSurface,
        ),
      ),
    ),
  );
}
