import 'package:material_ui/material_ui.dart';

/// Keeps [child] on screen but out of use while [isInert]: it takes no taps,
/// has no semantics and can't hold focus. A tap on it does nothing, rather
/// than reach what is behind it.
///
/// The tree keeps one shape either way, so the child keeps its state.
class InertWhen extends StatelessWidget {
  const InertWhen({required this.isInert, required this.child, super.key});

  final bool isInert;
  final Widget child;

  @override
  Widget build(BuildContext context) => AbsorbPointer(
    absorbing: isInert,
    child: ExcludeSemantics(
      excluding: isInert,
      child: ExcludeFocus(excluding: isInert, child: child),
    ),
  );
}
