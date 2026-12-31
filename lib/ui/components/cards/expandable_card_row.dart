import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/card_row_ink.dart';
import 'package:scaredy_cat/ui/components/cards/expand_chevron.dart';
import 'package:scaredy_cat/ui/components/motion/reveal_transition.dart';
import 'package:scaredy_cat/ui/components/scrolling/reveal_in_scroll_view.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// A row in a card that shows its [body] when tapped and hides it when
/// tapped again. Screen readers hear one button with its expanded state and
/// [semanticsLabel], so the header's glyphs are never read out.
class ExpandableCardRow extends StatefulWidget {
  const ExpandableCardRow({
    required this.semanticsLabel,
    required this.header,
    required this.body,
    this.isHeading = false,
    this.startsOpen = false,
    this.revealsWhenOpened = true,
    super.key,
  });

  final String semanticsLabel;

  /// The always-visible row, given the chevron to place at its end.
  final Widget Function(Widget chevron) header;
  final Widget body;

  /// Whether screen readers also hear the row as a heading.
  final bool isHeading;

  /// Read once, when the row is first built. Starting open never scrolls.
  final bool startsOpen;

  /// Whether the row scrolls itself into view each time a tap opens it.
  final bool revealsWhenOpened;

  @override
  State<ExpandableCardRow> createState() => _ExpandableCardRowState();
}

class _ExpandableCardRowState extends State<ExpandableCardRow>
    with SingleTickerProviderStateMixin {
  late bool _isExpanded = widget.startsOpen;
  late final AnimationController _expansion = AnimationController(
    vsync: this,
    value: _isExpanded ? 1 : 0,
  )..addStatusListener(_onExpansionStatus);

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
    if (!status.isCompleted || !widget.revealsWhenOpened) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isExpanded) revealInScrollView(context);
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        button: true,
        header: widget.isHeading,
        expanded: _isExpanded,
        label: widget.semanticsLabel,
        onTap: _toggle,
        excludeSemantics: true,
        child: CardRowInk(
          onTap: _toggle,
          child: widget.header(ExpandChevron(animation: _expansion)),
        ),
      ),
      RevealTransition(animation: _expansion, child: widget.body),
    ],
  );
}
