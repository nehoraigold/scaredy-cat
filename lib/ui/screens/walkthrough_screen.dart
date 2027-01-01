import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_progress.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/application/walkthrough/warning_trial.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_to_top_on.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/docked_actions_frame.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/walkthrough_actions.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/walkthrough_content.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/walkthrough_header.dart';

/// How the app works, in three steps that each start at the top of the page.
/// Back, from the header or the system, goes to the previous step, and
/// system Back closes the first one.
class WalkthroughScreen extends StatelessWidget {
  const WalkthroughScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<WalkthroughProgress>();
    final onBack = _backFrom(progress);
    return PopScope(
      canPop: onBack == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack?.call();
      },
      child: DockedActionsFrame(
        header: WalkthroughHeader(step: progress.step, onBack: onBack),
        content: _content(progress, context.watch<WarningTrial>()),
        actions: WalkthroughActions(
          next: progress.step.next,
          onNext: progress.show,
          onClose: () => _close(context),
        ),
      ),
    );
  }

  static Widget _content(WalkthroughProgress progress, WarningTrial trial) =>
      ScrollToTopOn(
        listenable: progress,
        child: WalkthroughContent(step: progress.step, trial: trial),
      );

  /// Null on the first step.
  static VoidCallback? _backFrom(WalkthroughProgress progress) =>
      switch (progress.step.previous) {
        final WalkthroughStep previous => () => progress.show(previous),
        null => null,
      };

  // Not maybePop, which the later steps block. Once this route has popped, a
  // second tap in the same frame would otherwise pop the shell too.
  static void _close(BuildContext context) {
    if (ModalRoute.isCurrentOf(context) != true) return;
    Navigator.pop(context);
  }
}
