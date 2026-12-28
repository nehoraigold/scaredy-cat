import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// The dark fade at the bottom of a screen, over the scrolling content and
/// under the floating bottom bar, so the glass stays readable over bright
/// rows. It never takes a tap.
class BottomFade extends StatelessWidget {
  const BottomFade({super.key});

  @override
  Widget build(BuildContext context) => const Align(
    alignment: Alignment.bottomCenter,
    child: IgnorePointer(
      child: SizedBox(
        width: double.infinity,
        height: AppSizes.bottomFadeHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: AppGradients.bottomFade),
        ),
      ),
    ),
  );
}
