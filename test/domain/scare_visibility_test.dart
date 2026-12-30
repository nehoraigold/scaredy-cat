import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';

void main() {
  for (final isSpoilerFree in [true, false]) {
    test('#422 AC-1: spoiler-free ${isSpoilerFree ? 'on hides' : 'off shows'} '
        'everything on the Movie page', () {
      final moviePage = ScareVisibility.preset(isSpoilerFree: isSpoilerFree)
          .moviePage;

      expect(moviePage.showsCounts, !isSpoilerFree);
      expect(moviePage.showsScareTimes, !isSpoilerFree);
      expect(moviePage.listStartsOpen, !isSpoilerFree);
    });
  }
}
