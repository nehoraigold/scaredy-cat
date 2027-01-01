import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_phase.dart';
import 'package:scaredy_cat/domain/playback/scare_countdown.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/motion/fade_switcher.dart';
import 'package:scaredy_cat/ui/components/timer/elapsed_line.dart';
import 'package:scaredy_cat/ui/components/timer/scare_countdown_number.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';
import 'package:scaredy_cat/ui/theme/app_timer_typography.dart';

/// The timer's readout inside its ring: a label, the time to the next jump
/// scare or the finished check, and the elapsed time. Only the check has gaps
/// around it. It needs a bounded height: the number and the gaps give up
/// height first when space is short.
class ScareCountdownHero extends StatelessWidget {
  const ScareCountdownHero({
    required this.phase,
    required this.countdown,
    required this.elapsed,
    required this.scareFilter,
    super.key,
  });

  final PlaybackPhase phase;

  /// Null when no jump scare is left, or when the time to it is hidden.
  final ScareCountdown? countdown;

  final Duration elapsed;

  /// Which scares the countdown runs to, so the label can say so.
  final ScareFilter scareFilter;

  /// Flexible, so on a small ring or at large text it shrinks before the
  /// text or the check does.
  static const _finishedGap = Flexible(child: SizedBox(height: AppSpacing.md));

  bool get _isFinished => phase == PlaybackPhase.finished;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        _rows(BoxConstraints(maxHeight: _maxLineHeight(constraints.maxHeight))),
  );

  /// The check keeps its size, so once its gaps are gone the two lines share
  /// what it leaves of [height] and scale down to fit. While the label
  /// cross-fades, the old one can be taller than the new one.
  double _maxLineHeight(double height) =>
      _isFinished ? (height - AppTimerLayout.statusIcon) / 2 : double.infinity;

  Widget _rows(BoxConstraints line) {
    final countdown = this.countdown;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ConstrainedBox(constraints: line, child: _label()),
        if (_isFinished) ...const [_finishedGap, _FinishedIcon(), _finishedGap],
        if (!_isFinished && countdown != null)
          Flexible(
            child: ScareCountdownNumber(countdown, scareFilter: scareFilter),
          ),
        ConstrainedBox(constraints: line, child: ElapsedLine(elapsed)),
      ],
    );
  }

  Widget _label() => FadeSwitcher(
    child: _HeroLabel(
      PlaybackPhaseLabel.of(phase, scareFilter: scareFilter),
      isImminent: phase == PlaybackPhase.imminent,
      key: _fadeGroupOf(phase),
    ),
  );

  // Pause, resume, finishing and a scare filter change cross-fade the label;
  // the changes while running, such as the red "Jump scare now", stay cuts.
  ValueKey<(PlaybackPhase, ScareFilter?)> _fadeGroupOf(PlaybackPhase phase) =>
      ValueKey(switch (phase) {
        PlaybackPhase.paused || PlaybackPhase.finished => (phase, null),
        _ => (PlaybackPhase.counting, scareFilter),
      });
}

/// A live region, so a screen reader announces each new label once, when it
/// appears, instead of the number every second.
class _HeroLabel extends StatelessWidget {
  const _HeroLabel(this.label, {required this.isImminent, super.key});

  final String label;
  final bool isImminent;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 1,
        style: _style(Theme.of(context).colorScheme),
      ),
    ),
  );

  TextStyle _style(ColorScheme colors) {
    const style = AppTimerTypography.timerLabel;
    if (!isImminent) {
      return style.copyWith(color: colors.onSurfaceVariant);
    }
    return style.copyWith(color: colors.error, fontWeight: FontWeight.w600);
  }
}

/// Decoration only: the live-region label above already says it.
class _FinishedIcon extends StatelessWidget {
  const _FinishedIcon();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: GlyphIcon(
      AppGlyph.checkCircle,
      color: Theme.of(context).colorScheme.secondary,
      size: const Size.square(AppTimerLayout.statusIcon),
    ),
  );
}
