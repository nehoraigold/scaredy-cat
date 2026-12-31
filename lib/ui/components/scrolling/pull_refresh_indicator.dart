import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/scrolling/pull_refresh_labels.dart';
import 'package:scaredy_cat/ui/components/scrolling/pull_refresh_phase.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// The circular arrow of a pull to refresh: fading in while pulling, bright
/// once armed, and turning once per [AppMotion.refreshTurn] while refreshing
/// (still under reduce motion). [progress] is the pull over the trigger.
class PullRefreshIndicator extends StatefulWidget {
  const PullRefreshIndicator({
    required this.phase,
    required this.progress,
    required this.labels,
    super.key,
  });

  final PullRefreshPhase phase;
  final double progress;
  final PullRefreshLabels labels;

  @override
  State<PullRefreshIndicator> createState() => _PullRefreshIndicatorState();
}

class _PullRefreshIndicatorState extends State<PullRefreshIndicator>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: AppMotion.refreshTurn,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateTurn();
  }

  @override
  void didUpdateWidget(PullRefreshIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateTurn();
  }

  void _updateTurn() {
    final turns =
        widget.phase == PullRefreshPhase.refreshing &&
        !AppMotion.isReduced(context);
    if (turns && !_turn.isAnimating) _turn.repeat();
    if (!turns) _turn.stop();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isPulling = widget.phase == PullRefreshPhase.pulling;
    final arrow = Opacity(
      opacity: isPulling ? widget.progress.clamp(0.0, 1.0) : 1,
      child: RotationTransition(
        turns: _turn,
        child: GlyphIcon(
          AppGlyph.refresh,
          color: isPulling ? scheme.onSurfaceVariant : scheme.secondary,
          size: const Size.square(AppSizes.refreshIcon),
        ),
      ),
    );
    final label = _label;
    if (label == null) return ExcludeSemantics(child: arrow);
    return Semantics(
      liveRegion: true,
      label: label,
      child: ExcludeSemantics(child: arrow),
    );
  }

  String? get _label => switch (widget.phase) {
    PullRefreshPhase.armed => widget.labels.armed,
    PullRefreshPhase.refreshing => widget.labels.refreshing,
    _ => null,
  };
}
