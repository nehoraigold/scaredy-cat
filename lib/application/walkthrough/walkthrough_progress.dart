import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';

/// Which step one visit to the walkthrough shows. Starts at the first.
class WalkthroughProgress extends ChangeNotifier {
  WalkthroughStep _step = WalkthroughStep.values.first;

  WalkthroughStep get step => _step;

  /// Takes the step to show rather than moving by one, so two taps on a
  /// button in one frame move once. Notifies only when [step] differs from
  /// the current one.
  void show(WalkthroughStep step) {
    if (step == _step) return;
    _step = step;
    notifyListeners();
  }
}
