import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/application/walkthrough/warning_trial.dart';
import 'package:scaredy_cat/ui/components/screen_parts/announce_if_current.dart';
import 'package:scaredy_cat/ui/formatting/walkthrough/walkthrough_words.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/spoiler_free_step.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/sync_step.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/warning_step.dart';

/// What the walkthrough shows at [step]. A new step replaces the old one at
/// once, and screen readers hear it once.
class WalkthroughContent extends StatefulWidget {
  const WalkthroughContent({
    required this.step,
    required this.trial,
    super.key,
  });

  final WalkthroughStep step;
  final WarningTrial trial;

  @override
  State<WalkthroughContent> createState() => _WalkthroughContentState();
}

class _WalkthroughContentState extends State<WalkthroughContent> {
  // Announced by hand rather than as a live region, which would read the
  // whole step as one node.
  @override
  void didUpdateWidget(WalkthroughContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step == widget.step) return;
    announceIfCurrent(context, WalkthroughWords.announcement(widget.step));
  }

  @override
  Widget build(BuildContext context) => switch (widget.step) {
    WalkthroughStep.warning => WarningStep(widget.trial),
    WalkthroughStep.sync => const SyncStep(),
    WalkthroughStep.spoilerFree => const SpoilerFreeStep(),
  };
}
