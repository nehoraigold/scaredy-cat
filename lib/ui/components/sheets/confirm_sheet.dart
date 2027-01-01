import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/sheets/sheet_shell.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

/// A [SheetShell] that asks before something the viewer can't undo. The safe
/// choice has the primary fill.
class ConfirmSheet extends StatelessWidget {
  const ConfirmSheet({
    required this.heading,
    required this.body,
    required this.keepLabel,
    required this.confirmLabel,
    super.key,
  });

  final String heading;
  final String body;
  final String keepLabel;
  final String confirmLabel;

  /// True only when the viewer confirmed. Tapping outside, swiping down or
  /// going back counts as keeping things as they are.
  static Future<bool> show(
    BuildContext context, {
    required Widget sheet,
  }) async => await SheetShell.show<bool>(context, sheet: sheet) ?? false;

  @override
  Widget build(BuildContext context) => SheetShell(
    heading: heading,
    body: Text(
      body,
      style: AppContentTypography.sheetBody.copyWith(
        color: AppLook.of(context).surface.sheetBody,
      ),
    ),
    actions: [
      PrimaryActionButton(
        label: keepLabel,
        onPressed: () => SheetShell.close(context, false),
      ),
      SecondaryActionButton(
        label: confirmLabel,
        onPressed: () => SheetShell.close(context, true),
      ),
    ],
  );
}
