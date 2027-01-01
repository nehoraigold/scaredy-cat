import 'package:material_ui/material_ui.dart';

/// Fades every glass surface below it to [opacity], from 0 (gone) to 1. An
/// `Opacity` or a `FadeTransition` above glass drops its blur until the fade
/// ends, so `GlassSurface` applies this to each of its layers instead.
class GlassFade extends InheritedWidget {
  const GlassFade({required this.opacity, required super.child, super.key});

  final double opacity;

  /// 1 with no [GlassFade] above.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassFade>()?.opacity ?? 1;

  @override
  bool updateShouldNotify(GlassFade oldWidget) => opacity != oldWidget.opacity;
}
