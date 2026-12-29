import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Watch Movie and the hint under it that says when to tap it.
class MovieWatchAction extends StatelessWidget {
  const MovieWatchAction({required this.onWatch, super.key});

  final VoidCallback onWatch;

  static const watchLabel = 'Watch Movie';
  static const watchHint =
      'Tap when the movie itself begins, after trailers and ads.';

  static const _hintPadding = EdgeInsets.fromLTRB(
    AppSpacing.hintInset,
    AppSpacing.hintTop,
    AppSpacing.hintInset,
    0,
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PrimaryActionButton(
        label: watchLabel,
        glyph: AppGlyph.play,
        onPressed: onWatch,
      ),
      Padding(
        padding: _hintPadding,
        child: Text(
          watchHint,
          textAlign: TextAlign.center,
          style: AppContentTypography.hint.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ],
  );
}
