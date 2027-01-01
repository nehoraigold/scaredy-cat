import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// A full-width, text-weight action with no fill or edge, such as the warning
/// test offer's "Not now": a lilac label, centered.
///
/// The height is a minimum, so large text grows the button instead of
/// clipping the label. It stays silent through the theme's button style.
class TextActionButton extends StatelessWidget {
  const TextActionButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: Theme.of(context).colorScheme.secondary,
      minimumSize: const Size.fromHeight(AppSizes.textAction),
      // The mockup's 44, which is iOS's minimum target, instead of
      // Material's padding to 48, which would grow the card.
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: AppContentTypography.buttonLabel(
        Theme.of(context),
        AppContentTypography.textAction,
      ),
    ),
    child: Text(label, textAlign: TextAlign.center),
  );
}
