import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/ui/components/card_row_ink.dart';
import 'package:scaredy_cat/ui/components/expand_chevron.dart';
import 'package:scaredy_cat/ui/components/jump_scare_row.dart';
import 'package:scaredy_cat/ui/components/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/components/reveal_in_scroll_view.dart';
import 'package:scaredy_cat/ui/components/reveal_transition.dart';
import 'package:scaredy_cat/ui/formatting/format_duration.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// One jump scare as a row in the Movie card: its type and time, with the
/// description hidden until tapped so the list never spoils the movie.
///
/// [followsDivider] is true for every row under a hairline. The mockup's
/// rows are 62 tall counting that line, so these rows give it 1 dp back.
class JumpScareTile extends StatefulWidget {
  const JumpScareTile(this.jumpScare, {this.followsDivider = false, super.key});

  final JumpScare jumpScare;
  final bool followsDivider;

  @override
  State<JumpScareTile> createState() => _JumpScareTileState();
}

class _JumpScareTileState extends State<JumpScareTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _expansion = AnimationController(vsync: this)
    ..addStatusListener(_onExpansionStatus);
  bool _isExpanded = false;

  // Reruns when reduce motion changes, so the next toggle follows it.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _expansion.duration = AppMotion.duration(context, AppMotion.move);
  }

  @override
  void dispose() {
    _expansion.dispose();
    super.dispose();
  }

  // Forward or reverse from wherever the animation is, so a tap mid-way
  // turns it around instead of jumping.
  void _toggle() {
    setState(() => _isExpanded = !_isExpanded);
    unawaited(_isExpanded ? _expansion.forward() : _expansion.reverse());
  }

  // The status completes during the tick, before that frame lays out the
  // full height, so the reveal waits for the frame to finish.
  void _onExpansionStatus(AnimationStatus status) {
    if (!status.isCompleted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isExpanded) revealInScrollView(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final style = JumpScareTypeStyle.of(widget.jumpScare.type);
    final time = formatDuration(widget.jumpScare.time);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // One button node, so the glyphs are never read out.
        Semantics(
          button: true,
          expanded: _isExpanded,
          label: '$time, ${style.label}',
          onTap: _toggle,
          excludeSemantics: true,
          child: CardRowInk(onTap: _toggle, child: _row(style, time)),
        ),
        RevealTransition(animation: _expansion, child: _description(context)),
      ],
    );
  }

  Widget _row(JumpScareTypeStyle style, String time) => JumpScareRow(
    style: style,
    time: time,
    followsDivider: widget.followsDivider,
    trailing: ExpandChevron(animation: _expansion),
  );

  static const _descriptionPadding = EdgeInsetsDirectional.only(
    start: AppSpacing.rowStart + AppSizes.scareIcon + AppSpacing.scareRowGap,
    end: AppSpacing.rowStart,
    bottom: AppSpacing.rowStart,
  );

  Widget _description(BuildContext context) => Padding(
    padding: _descriptionPadding,
    child: Text(
      widget.jumpScare.description,
      style: AppContentTypography.rowDetail.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}
