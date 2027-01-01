import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The walkthrough's buttons: Next over Skip, or Done alone on the last step.
class WalkthroughActions extends StatelessWidget {
  const WalkthroughActions({
    required this.next,
    required this.onNext,
    required this.onClose,
    super.key,
  });

  static const nextLabel = 'Next';
  static const doneLabel = 'Done';
  static const skipLabel = 'Skip';

  /// The step Next goes to. Null on the last step.
  final WalkthroughStep? next;
  final ValueChanged<WalkthroughStep> onNext;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.dockGap,
    children: [_primary(), _skip()],
  );

  Widget _primary() => switch (next) {
    final WalkthroughStep next => PrimaryActionButton(
      label: nextLabel,
      onPressed: () => onNext(next),
    ),
    null => PrimaryActionButton(label: doneLabel, onPressed: onClose),
  };

  // Hidden, it keeps its space, so the primary button never moves. Not
  // Visibility.maintain, which would also keep it for screen readers.
  Widget _skip() => Visibility(
    visible: next != null,
    maintainSize: true,
    maintainAnimation: true,
    maintainState: true,
    child: SecondaryActionButton(label: skipLabel, onPressed: onClose),
  );
}
