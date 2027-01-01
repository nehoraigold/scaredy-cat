import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/guide_row.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/walkthrough_step_layout.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The walkthrough's second step: how to pick a movie, start the timer with
/// it, and get back in sync.
class SyncStep extends StatelessWidget {
  const SyncStep({super.key});

  static const rows = [
    GuideRow(
      glyph: AppGlyph.movies,
      title: 'Pick your movie',
      text: 'Browse or search the list.',
    ),
    GuideRow(
      glyph: AppGlyph.play,
      title: 'Start together',
      text:
          'Tap ${MovieScreen.watchLabel} as it begins. Pause when you pause '
          'it.',
    ),
    GuideRow(
      glyph: AppGlyph.skipForward,
      title: 'Out of sync?',
      text: "Tap the arrows, or hold the ring's dot and drag it.",
    ),
  ];

  @override
  Widget build(BuildContext context) => const WalkthroughStepLayout(
    step: WalkthroughStep.sync,
    content: [
      Padding(
        padding: EdgeInsets.only(top: AppSpacing.lg),
        child: DividedCard(children: rows),
      ),
    ],
  );
}
