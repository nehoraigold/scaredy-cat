import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/app_card.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/status_message.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A card that says a status in words, with an optional action below. A
/// change of [stateKey] fades the content, never the card, and is announced.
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
        child: AnimatedSwitcher(
          duration: AppMotion.duration(context, AppMotion.fade),
          child: _content(),
        ),
      ),
    ),
  );

  Widget _content() => Column(
    key: ValueKey(stateKey),
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.statusCardGap,
    children: [_MessageRow(message), ?action],
  );
}

class _MessageRow extends StatelessWidget {
  const _MessageRow(this.message);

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
