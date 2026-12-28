import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/status_message.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// A Ready screen card that says a status in words, with an optional action
/// below. A change of [stateKey] fades the content and is announced.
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
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Semantics(
          liveRegion: true,
          child: AnimatedSwitcher(
            duration: AppMotion.duration(context, AppMotion.fade),
            child: _content(),
          ),
        ),
      ),
    );
  }

  Widget _content() => Column(
    key: ValueKey(stateKey),
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [_MessageRow(message), ?action],
  );
}

class _MessageRow extends StatelessWidget {
  const _MessageRow(this.message);

  final StatusMessage message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = message.isWarning ? scheme.error : scheme.onSurface;
    return Row(
      children: [
        ExcludeSemantics(
          child: Icon(
            message.icon,
            size: AppSizes.statusCardIcon,
            color: color,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            message.text,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
