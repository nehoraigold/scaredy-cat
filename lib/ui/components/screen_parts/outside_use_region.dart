import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Calls [onOutsideUse] when anything outside [child] is used while [isOpen].
/// A touch outside does nothing else, but a screen reader's action also acts,
/// because Flutter can't consume it.
class OutsideUseRegion extends StatefulWidget {
  const OutsideUseRegion({
    required this.isOpen,
    required this.groupId,
    required this.onOutsideUse,
    required this.child,
    super.key,
  });

  final bool isOpen;

  /// Regions with the same id count as inside each other.
  final Object groupId;

  final VoidCallback onOutsideUse;

  /// Must not offer increase, decrease or custom actions: they always count
  /// as outside.
  final Widget child;

  @override
  State<OutsideUseRegion> createState() => _OutsideUseRegionState();
}

class _OutsideUseRegionState extends State<OutsideUseRegion> {
  @override
  void initState() {
    super.initState();
    SemanticsBinding.instance.addSemanticsActionListener(_onSemanticsAction);
  }

  @override
  void dispose() {
    SemanticsBinding.instance.removeSemanticsActionListener(_onSemanticsAction);
    super.dispose();
  }

  // The binding reports the whole app's actions, also those on a route above.
  void _onSemanticsAction(SemanticsActionEvent event) {
    if (!widget.isOpen || !_isMissedByTapRegion(event.type)) return;
    if (ModalRoute.isCurrentOf(context) == false) return;
    widget.onOutsideUse();
  }

  // TapRegion already hears a screen reader's tap and long press.
  static bool _isMissedByTapRegion(SemanticsAction action) => switch (action) {
    SemanticsAction.increase ||
    SemanticsAction.decrease ||
    SemanticsAction.customAction => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) => TapRegion(
    groupId: widget.groupId,
    enabled: widget.isOpen,
    consumeOutsideTaps: true,
    onTapOutside: (_) => widget.onOutsideUse(),
    child: widget.child,
  );
}
