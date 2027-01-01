import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/raised_surface.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sheet_layout.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// The look and motion of every bottom sheet: a raised surface floating just
/// above the bottom edge, with a [heading], a [body] and full-width
/// [actions] under them. It scrolls when large text makes it too tall.
class SheetShell extends StatelessWidget {
  const SheetShell({
    required this.heading,
    required this.body,
    required this.actions,
    this.gap = AppSheetLayout.sheetGap,
    this.bodyBottom = AppSheetLayout.sheetBodyBottom,
    this.textInset = AppSheetLayout.sheetTextInset,
    super.key,
  });

  final String heading;
  final Widget body;
  final List<Widget> actions;

  /// Between the blocks, and the extra space below the body.
  final double gap;
  final double bodyBottom;

  /// In from the actions' sides, for the heading and the body.
  final double textInset;

  static const dismissLabel = 'Dismiss';

  static final BorderRadius borderRadius = BorderRadius.circular(
    AppRadius.sheet,
  );

  /// Shows [sheet], which builds a [SheetShell]. Answers what [close] was
  /// given, or null after a tap outside, a swipe down or going back.
  static Future<T?> show<T>(BuildContext context, {required Widget sheet}) =>
      showModalBottomSheet<T>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        barrierLabel: dismissLabel,
        barrierColor: AppSurfaceColors.scrim,
        backgroundColor: AppSurfaceColors.sheetFill,
        sheetAnimationStyle: _animation(context),
        builder: (_) => sheet,
      );

  /// Closes the sheet around [context]. Once the sheet has closed, a second
  /// tap in the same frame would otherwise pop the screen under it.
  static void close<T>(BuildContext context, [T? result]) {
    if (ModalRoute.isCurrentOf(context) != true) return;
    Navigator.of(context).pop(result);
  }

  // The scrim fades with the route over the same duration. The leave curve is
  // flipped because a reversing animation runs its curve from 1 down to 0.
  static AnimationStyle _animation(BuildContext context) =>
      AppMotion.isReduced(context)
      ? AnimationStyle.noAnimation
      : AnimationStyle(
          duration: AppMotion.sheet,
          reverseDuration: AppMotion.sheet,
          curve: AppMotion.standard,
          reverseCurve: AppMotion.exit.flipped,
        );

  static const _edge = EdgeInsets.fromLTRB(
    AppSheetLayout.sheetEdge,
    0,
    AppSheetLayout.sheetEdge,
    AppSheetLayout.sheetEdge,
  );

  static const _padding = EdgeInsets.fromLTRB(
    AppSheetLayout.sheetSide,
    AppSheetLayout.sheetTop,
    AppSheetLayout.sheetSide,
    AppSheetLayout.sheetBottom,
  );

  // The sheet floats over the home indicator area, as in the mockup; its
  // bottom padding keeps the buttons clear of the indicator.
  @override
  Widget build(BuildContext context) => Padding(
    padding: _edge,
    child: RaisedSurface(
      gradient: AppGradients.sheet,
      depth: AppElevation.sheet,
      borderRadius: borderRadius,
      child: SingleChildScrollView(padding: _padding, child: _content(context)),
    ),
  );

  Widget _content(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: gap,
    children: [
      _inset(_heading(context)),
      Padding(
        padding: EdgeInsets.only(bottom: bodyBottom),
        child: _inset(body),
      ),
      ...actions,
    ],
  );

  Widget _inset(Widget child) => Padding(
    padding: EdgeInsets.symmetric(horizontal: textInset),
    child: child,
  );

  Widget _heading(BuildContext context) => Semantics(
    header: true,
    child: Text(
      heading,
      style: AppTypography.sheetHeading.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );
}
