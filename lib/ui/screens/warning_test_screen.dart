import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/warnings/background_warning_check.dart';
import 'package:scaredy_cat/application/warnings/warning_test_controller.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/motion/fade_switcher.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/docked_actions_frame.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_actions.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_content.dart';

/// The background warning test: each step's content scrolls behind its
/// buttons, which float at the bottom. A new step fades in.
class WarningTestScreen extends StatelessWidget {
  const WarningTestScreen({super.key});

  static const title = 'Test warnings';

  @override
  Widget build(BuildContext context) {
    final test = context.watch<WarningTestController>();
    final check = context.watch<BackgroundWarningCheck>();
    final destination = context.read<WarningDestination>();
    return DockedActionsFrame(
      header: const ScreenHeader(title: title),
      content: _content(test, check, destination),
      actions: _actions(context, test, check, destination),
    );
  }

  static Widget _content(
    WarningTestController test,
    BackgroundWarningCheck check,
    WarningDestination destination,
  ) => FadeSwitcher(
    child: WarningTestContent(
      key: ValueKey(test.step),
      step: test.step,
      destination: destination,
      access: check.access,
      onTurnOn: () => unawaited(check.request()),
      secondsLeft: test.secondsLeft,
      givenAnswer: test.givenAnswer,
    ),
  );

  static Widget _actions(
    BuildContext context,
    WarningTestController test,
    BackgroundWarningCheck check,
    WarningDestination destination,
  ) {
    final canSend = check.access == BackgroundWarningAccess.allowed;
    return FadeSwitcher(
      child: WarningTestActions(
        key: ValueKey((test.step, canSend)),
        step: test.step,
        canSend: canSend,
        destination: destination,
        test: test,
        onDone: () => _done(context),
      ),
    );
  }

  // Once Done or Back has popped this route, a second tap in the same frame
  // would otherwise pop Warnings too.
  static void _done(BuildContext context) {
    if (ModalRoute.isCurrentOf(context) != true) return;
    unawaited(Navigator.maybePop(context));
  }
}
