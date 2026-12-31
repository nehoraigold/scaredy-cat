import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';

void main() {
  for (final isSpoilerFree in [true, false]) {
    test('#121 AC-1: spoiler-free ${isSpoilerFree ? 'on hides' : 'off shows'} '
        'the counts on the Movies list', () {
      final moviesList = ScareVisibility.preset(isSpoilerFree: isSpoilerFree)
          .moviesList;

      expect(moviesList.showsCounts, !isSpoilerFree);
    });

    test('#422 AC-1: spoiler-free ${isSpoilerFree ? 'on hides' : 'off shows'} '
        'everything on the Movie page', () {
      final moviePage = ScareVisibility.preset(isSpoilerFree: isSpoilerFree)
          .moviePage;

      expect(moviePage.showsCounts, !isSpoilerFree);
      expect(moviePage.showsScareTimes, !isSpoilerFree);
      expect(moviePage.listStartsOpen, !isSpoilerFree);
    });

    test('#108 AC-1: spoiler-free ${isSpoilerFree ? 'on hides' : 'off shows'} '
        'the description on the timer, and neither the countdown nor the '
        'intensity changes', () {
      final timer = ScareVisibility.preset(isSpoilerFree: isSpoilerFree).timer;

      expect(timer.showsCountdown, isTrue);
      expect(timer.showsIntensity, isTrue);
      expect(timer.showsDescription, !isSpoilerFree);
    });
  }

  test('#405 AC-4: the timer shows scare times only with spoiler-free off', () {
    expect(ScareVisibility.everything.timer.showsScareTimes, isTrue);
    expect(ScareVisibility.spoilerFree.timer.showsScareTimes, isFalse);
  });

  test('#108 AC-1: preset picks one of the two named values', () {
    expect(
      ScareVisibility.preset(isSpoilerFree: false),
      same(ScareVisibility.everything),
    );
    expect(
      ScareVisibility.preset(isSpoilerFree: true),
      same(ScareVisibility.spoilerFree),
    );
  });
}
