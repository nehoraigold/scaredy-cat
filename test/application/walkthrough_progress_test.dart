import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_progress.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';

void main() {
  test('the steps run warning, sync, spoiler-free, with no step past either '
      'end', () {
    expect(WalkthroughStep.warning.previous, isNull);
    expect(WalkthroughStep.warning.next, WalkthroughStep.sync);
    expect(WalkthroughStep.sync.previous, WalkthroughStep.warning);
    expect(WalkthroughStep.sync.next, WalkthroughStep.spoilerFree);
    expect(WalkthroughStep.spoilerFree.previous, WalkthroughStep.sync);
    expect(WalkthroughStep.spoilerFree.next, isNull);
  });

  group('WalkthroughProgress', () {
    late WalkthroughProgress progress;
    late List<WalkthroughStep> shown;

    setUp(() {
      progress = WalkthroughProgress();
      addTearDown(progress.dispose);
      shown = [];
      progress.addListener(() => shown.add(progress.step));
    });

    test('starts at the first step', () {
      expect(progress.step, WalkthroughStep.warning);
    });

    test('notifies with each new step, in either direction', () {
      progress
        ..show(WalkthroughStep.sync)
        ..show(WalkthroughStep.spoilerFree)
        ..show(WalkthroughStep.sync);

      expect(shown, [
        WalkthroughStep.sync,
        WalkthroughStep.spoilerFree,
        WalkthroughStep.sync,
      ]);
    });

    test('showing the current step again notifies nobody', () {
      progress
        ..show(WalkthroughStep.warning)
        ..show(WalkthroughStep.sync)
        ..show(WalkthroughStep.sync);

      expect(shown, [WalkthroughStep.sync]);
    });
  });
}
