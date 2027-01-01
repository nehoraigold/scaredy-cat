import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/pressed_fill.dart';
import 'package:scaredy_cat/ui/theme/app_content_label_layout.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';

/// One content label, such as "gore": a line of [text] on a faint lilac
/// fill. Text too wide for its room scales down instead of wrapping.
class ContentLabelTag extends StatelessWidget {
  const ContentLabelTag(this.text, {this.isPressed = false, super.key});

  final String text;
  final bool isPressed;

  static final BorderRadius borderRadius = BorderRadius.circular(
    AppRadius.contentLabel,
  );

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppContentLabelLayout.tagSide,
    vertical: AppContentLabelLayout.tagVertical,
  );

  /// The width of the tag with [text] in [context]'s text settings, and
  /// never more than [maxWidth].
  static double widthOf(BuildContext context, String text, double maxWidth) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: _resolvedStyle(context)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width + _padding.horizontal;
    painter.dispose();
    return min(width, maxWidth);
  }

  // What Text resolves its style to, so the measured width is the drawn one.
  static TextStyle _resolvedStyle(BuildContext context) {
    final style = DefaultTextStyle.of(context).style
        .merge(AppContentTypography.contentLabel);
    return MediaQuery.boldTextOf(context)
        ? style.copyWith(fontWeight: FontWeight.bold)
        : style;
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppLook.of(context).surface.contentLabelFill,
      borderRadius: borderRadius,
    ),
    child: PressedFill(
      isPressed: isPressed,
      color: AppLook.of(context).surface.rowPressed,
      borderRadius: borderRadius,
      child: Padding(
        padding: _padding,
        child: FittedBox(fit: BoxFit.scaleDown, child: _label(context)),
      ),
    ),
  );

  Widget _label(BuildContext context) => Text(
    text,
    maxLines: 1,
    style: AppContentTypography.contentLabel.copyWith(
      color: Theme.of(context).colorScheme.secondary,
    ),
  );
}
