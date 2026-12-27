import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/caps_text.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// The now-playing bar's phase [label], fading when it changes, over the
/// movie's [title] on one line.
class NowPlayingTitleBlock extends StatelessWidget {
  const NowPlayingTitleBlock({
    required this.label,
    required this.title,
    super.key,
  });

  final String label;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.fade,
          layoutBuilder: (current, previous) => Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [...previous, ?current],
          ),
          child: CapsText(
            label,
            key: ValueKey(label),
            style: AppTypography.label(theme),
          ),
        ),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyLarge,
        ),
      ],
    );
  }
}
