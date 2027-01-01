import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// A bottom sheet whose scrim follows the look while the sheet is open.
/// `showModalBottomSheet` would keep the scrim's color from when it opened.
final class SheetRoute<T> extends ModalBottomSheetRoute<T> {
  /// Opens from [context], whose themes the sheet keeps.
  SheetRoute.from(
    BuildContext context, {
    required super.builder,
    required super.barrierLabel,
    required super.sheetAnimationStyle,
  }) : super(
         isScrollControlled: true,
         useSafeArea: true,
         backgroundColor: AppSurfaceColors.sheetFill,
         barrierOnTapHint: _tapHint(MaterialLocalizations.of(context)),
         capturedThemes: InheritedTheme.capture(
           from: context,
           to: Navigator.of(context).context,
         ),
       );

  static String _tapHint(MaterialLocalizations localizations) =>
      localizations.scrimOnTapHint(localizations.bottomSheetLabel);

  @override
  Color get barrierColor => AppLook.of(navigator!.context).surface.scrim;

  // The route builds its barrier only once, so the barrier itself has to
  // depend on the look.
  @override
  Widget buildModalBarrier() => Builder(
    builder: (context) {
      AppLook.of(context);
      return super.buildModalBarrier();
    },
  );
}
