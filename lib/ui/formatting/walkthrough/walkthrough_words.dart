import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/ui/formatting/text/detail_separator.dart';

/// What each walkthrough step is called, and how screen readers hear where
/// it is.
abstract final class WalkthroughWords {
  static String title(WalkthroughStep step) => switch (step) {
    WalkthroughStep.warning => 'Brace for every scare',
    WalkthroughStep.sync => 'Keep time with the movie',
    WalkthroughStep.spoilerFree => 'You choose what you see',
  };

  static String detail(WalkthroughStep step) => switch (step) {
    WalkthroughStep.warning => 'Your phone buzzes when a jump scare is coming.',
    WalkthroughStep.sync => 'Warnings follow the timer.',
    WalkthroughStep.spoilerFree => 'Warnings are the same either way.',
  };

  /// "Step 2 of 3".
  static String position(WalkthroughStep step) =>
      'Step ${step.index + 1} of ${WalkthroughStep.values.length}';

  /// What a newly shown step says: where it is, then its title.
  static String announcement(WalkthroughStep step) =>
      [position(step), title(step)].join(DetailSeparator.spoken);
}
