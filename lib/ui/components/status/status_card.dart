import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/app_card.dart';
import 'package:scaredy_cat/ui/components/motion/reducible_animated_size.dart';
import 'package:scaredy_cat/ui/components/motion/sized_to_incoming_layout.dart';
import 'package:scaredy_cat/ui/components/status/status_message.dart';
import 'package:scaredy_cat/ui/components/status/status_message_row.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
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
        // It clips, so a leaving action fades inside the shrinking card.
        child: ReducibleAnimatedSize(
          duration: AppMotion.move,
          alignment: Alignment.topCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _fading(
                context,
                StatusMessageRow(message, key: ValueKey(message)),
              ),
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
}
