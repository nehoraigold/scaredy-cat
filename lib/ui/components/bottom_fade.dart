import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// The dark fade at the bottom of a screen, over the scrolling content and
/// under the floating bottom bar, so the glass stays readable over bright
/// rows. It never takes a tap.
class BottomFade extends StatelessWidget {
  const BottomFade({super.key}) : _barAreaOnly = false;

  /// Covers only the bottom bar's area: the body's bottom padding under
  /// `Scaffold.extendBody`, so a list that ends clear of the bar also ends
  /// clear of the fade.
  const BottomFade.barArea({super.key}) : _barAreaOnly = true;

  final bool _barAreaOnly;

  // Read here, inside the body: only there does the padding include the bar.
  double _height(BuildContext context) => _barAreaOnly
      ? MediaQuery.paddingOf(context).bottom
      : AppSizes.bottomFadeHeight;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomCenter,
    child: IgnorePointer(
      child: SizedBox(
        width: double.infinity,
        height: _height(context),
        child: const DecoratedBox(
          decoration: BoxDecoration(gradient: AppGradients.bottomFade),
        ),
      ),
    ),
  );
}
