import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/app_card.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/sized_to_incoming_layout.dart';
import 'package:scaredy_cat/ui/components/status_message.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A card that says a status in words, with an optional action below. A
/// change of [message] cross-fades the words and a change of [stateKey] the
/// action, never the card. The card slides to its new height with its
/// content top-aligned, and every change is announced.
class StatusCard extends StatelessWidget {
  const StatusCard({
    required this.message,
    required this.stateKey,
    this.action,
    super.key,
  });

  final StatusMessage message;
  final Object stateKey;
  final Widget? action;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.statusCardPadding),
      child: Semantics(
        liveRegion: true,
        child: _resizing(
          context,
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _fading(context, _MessageRow(message, key: ValueKey(message))),
              _fading(context, _action()),
            ],
          ),
        ),
      ),
    ),
  );

  // The gap belongs to the action, so it leaves with it.
  Widget _action() => action == null
      ? SizedBox.shrink(key: ValueKey(stateKey))
      : Padding(
          key: ValueKey(stateKey),
          padding: const EdgeInsets.only(top: AppSpacing.statusCardGap),
          child: action,
        );

  static Widget _fading(BuildContext context, Widget child) => AnimatedSwitcher(
    duration: AppMotion.duration(context, AppMotion.fade),
    layoutBuilder: SizedToIncomingLayout.top,
    child: child,
  );

  // AnimatedSize asserts with a zero duration, so reduced motion skips it.
  // It clips, so a leaving action fades inside the shrinking card.
  static Widget _resizing(BuildContext context, Widget child) {
    if (AppMotion.isReduced(context)) return child;
    return AnimatedSize(
      duration: AppMotion.move,
      curve: AppMotion.standard,
      alignment: Alignment.topCenter,
      child: child,
    );
  }
}

class _MessageRow extends StatelessWidget {
  const _MessageRow(this.message, {super.key});

  final StatusMessage message;

  // A warning draws its words in the error color too, so the color is
  // never the only signal.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warning = message.isWarning;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.statusCardGap,
      children: [
        ExcludeSemantics(
          child: GlyphIcon(
            message.glyph,
            color: warning ? scheme.error : scheme.secondary,
            size: const Size.square(AppSizes.statusCardIcon),
          ),
        ),
        Expanded(
          child: Text(
            message.text,
            style: AppContentTypography.statusMessage.copyWith(
              color: warning ? scheme.error : scheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
