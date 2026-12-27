import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// The now-playing bar's phase [label] in sentence case, fading when it
/// changes, over the movie's [title] on one line.
class NowPlayingTitleBlock extends StatelessWidget {
  const NowPlayingTitleBlock({
    required this.label,
    required this.title,
    super.key,
  });

  final String label;
  final String title;

  static const FontWeight _titleWeight = FontWeight.w600;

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
          child: Text(
            label,
            key: ValueKey(label),
            style: AppTypography.caption(theme),
          ),
        ),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyLarge?.copyWith(fontWeight: _titleWeight),
        ),
      ],
    );
  }
}
