import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// One silent tap target: no sound, no haptic, no splash and no ink
/// highlight. It reports whether it is pressed to [builder], which can draw
/// the pressed state with a `PressedFill`.
class SilentTapTarget extends StatefulWidget {
  const SilentTapTarget({
    required this.onTap,
    required this.builder,
    this.onLongPress,
    this.borderRadius,
    this.excludeFromSemantics = false,
    super.key,
  });

  /// Null disables the tap and the pressed state.
  final VoidCallback? onTap;

  /// Works even when [onTap] is null.
  final VoidCallback? onLongPress;

  /// The shape of the hover and focus highlights.
  final BorderRadius? borderRadius;
  final bool excludeFromSemantics;
  final Widget Function(BuildContext context, bool isPressed) builder;

  @override
  State<SilentTapTarget> createState() => _SilentTapTargetState();
}

class _SilentTapTargetState extends State<SilentTapTarget> {
  bool _isHighlighted = false;

  // InkWell also highlights a press that can only become a long press.
  bool get _isPressed => _isHighlighted && widget.onTap != null;

  void _onHighlightChanged(bool isHighlighted) =>
      setState(() => _isHighlighted = isHighlighted);

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      borderRadius: widget.borderRadius,
      enableFeedback: false,
      excludeFromSemantics: widget.excludeFromSemantics,
      splashFactory: NoSplash.splashFactory,
      highlightColor: AppSurfaceColors.noInkHighlight,
      onHighlightChanged: _onHighlightChanged,
      child: widget.builder(context, _isPressed),
    ),
  );
}
