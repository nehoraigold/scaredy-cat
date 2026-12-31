import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// One silent tap target: no sound, no haptic, no splash and no ink
/// highlight. It reports whether it is pressed to [builder], which can draw
/// the pressed state with a `PressedFill`.
class SilentTapTarget extends StatefulWidget {
  const SilentTapTarget({
    required this.onTap,
    required this.builder,
    this.borderRadius,
    this.excludeFromSemantics = false,
    super.key,
  });

  /// Null disables the target: no tap and no pressed state.
  final VoidCallback? onTap;

  /// The shape of the hover and focus highlights.
  final BorderRadius? borderRadius;
  final bool excludeFromSemantics;
  final Widget Function(BuildContext context, bool isPressed) builder;

  @override
  State<SilentTapTarget> createState() => _SilentTapTargetState();
}

class _SilentTapTargetState extends State<SilentTapTarget> {
  bool _isPressed = false;

  void _onHighlightChanged(bool isPressed) =>
      setState(() => _isPressed = isPressed);

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: widget.onTap,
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
