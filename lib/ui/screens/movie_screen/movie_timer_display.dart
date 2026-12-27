import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';
import 'package:scaredy_cat/ui/components/next_scare_card.dart';
import 'package:scaredy_cat/ui/components/playback_progress.dart';
import 'package:scaredy_cat/ui/components/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The timer's display: the countdown hero, the next scare and the progress
/// bar, each showing only what [visibility] allows.
class MovieTimerDisplay extends StatelessWidget {
  const MovieTimerDisplay(this.playback, {required this.visibility, super.key});

  final PlaybackController playback;
  final ScareVisibility visibility;

  @override
  Widget build(BuildContext context) {
    final countdown = playback.countdown;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The phase uses the real countdown, so hiding the number never
        // changes the label.
        ScareCountdownHero(
          phase: PlaybackPhase.of(playback.status, countdown),
          countdown: visibility.countdown ? countdown : null,
        ),
        const SizedBox(height: AppSpacing.xl),
        PlaybackProgress(
          progress: playback.progress,
          elapsed: playback.elapsed,
        ),
        // Below the hero, so at large text the hero still fits unscrolled.
        ..._nextScare(),
      ],
    );
  }

  List<Widget> _nextScare() {
    final next = playback.nextJumpScare;
    final isFinished = playback.status == PlaybackStatus.finished;
    final hasContent = visibility.intensity || visibility.description;
    if (next == null || isFinished || !hasContent) return const [];
    return [
      const SizedBox(height: AppSpacing.xl),
      Center(
        child: NextScareCard(scare: next, visibility: visibility),
      ),
    ];
  }
}
