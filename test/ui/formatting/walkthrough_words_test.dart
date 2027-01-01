import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/ui/formatting/walkthrough/walkthrough_words.dart';

void main() {
  test('positions count from 1 to the number of steps', () {
    expect(WalkthroughStep.values.map(WalkthroughWords.position), [
      'Step 1 of 3',
      'Step 2 of 3',
      'Step 3 of 3',
    ]);
  });

  test('an announcement is the position, then the title', () {
    for (final step in WalkthroughStep.values) {
      expect(
        WalkthroughWords.announcement(step),
        '${WalkthroughWords.position(step)}, ${WalkthroughWords.title(step)}',
      );
    }
  });
}
