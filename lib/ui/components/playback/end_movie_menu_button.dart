import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_capsule_label.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/motion/fade_switcher.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// The timer header's round "…" glass button, which widens from its end
/// into the End movie capsule as [openness] goes from 0 to 1.
class EndMovieMenuButton extends StatelessWidget {
  const EndMovieMenuButton({
    required this.openness,
    required this.isOpen,
    required this.onOpen,
    required this.onEnd,
    required this.onClose,
    super.key,
  });

  static const moreLabel = 'More options';
  static const endLabel = 'End movie';

  static final _capsule = BorderRadius.circular(AppRadius.capsule);
  static const _labelPadding = EdgeInsets.symmetric(horizontal: AppSpacing.md);

  /// Already curved: 0 is closed, 1 open.
  final Animation<double> openness;
  final bool isOpen;
  final VoidCallback onOpen;
  final VoidCallback onEnd;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final onTap = isOpen ? onEnd : onOpen;
    return Semantics(
      button: true,
      label: isOpen ? endLabel : moreLabel,
      onTap: onTap,
      onDismiss: isOpen ? onClose : null,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: openness,
        builder: _sized,
        child: GlassSurface(
          borderRadius: _capsule,
          onTap: onTap,
          child: FadeSwitcher(child: isOpen ? _label() : _dots(context)),
        ),
      ),
    );
  }

  Widget _sized(BuildContext context, Widget? child) => SizedBox(
    width: lerpDouble(
      AppSizes.backButton,
      AppTimerLayout.endMovieMenuWidth,
      openness.value,
    ),
    height: AppSizes.backButton,
    child: child,
  );

  // Laid out at the open width and clipped by the capsule, so the label
  // never rescales while the width animates.
  Widget _label() => const OverflowBox(
    key: ValueKey(endLabel),
    alignment: AlignmentDirectional.centerEnd,
    minWidth: AppTimerLayout.endMovieMenuWidth,
    maxWidth: AppTimerLayout.endMovieMenuWidth,
    child: Center(child: GlassCapsuleLabel(endLabel, padding: _labelPadding)),
  );

  Widget _dots(BuildContext context) => Align(
    key: const ValueKey(moreLabel),
    alignment: AlignmentDirectional.centerEnd,
    child: SizedBox.square(
      dimension: AppSizes.backButton,
      child: Center(
        child: GlyphIcon(
          AppGlyph.more,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    ),
  );
}
