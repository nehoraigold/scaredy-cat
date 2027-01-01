import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_glass_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_now_playing_layout.dart';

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

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppNowPlayingLayout.nowPlayingLabelGap,
    children: [
      AnimatedSwitcher(
        duration: AppMotion.duration(context, AppMotion.fade),
        layoutBuilder: (current, previous) => Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [...previous, ?current],
        ),
        child: Text(
          label,
          key: ValueKey(label),
          style: AppGlassTypography.nowPlayingLabel.copyWith(
            color: AppLook.of(context).glass.onAccentMuted,
          ),
        ),
      ),
      Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppGlassTypography.nowPlayingTitle.copyWith(
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    ],
  );
}
