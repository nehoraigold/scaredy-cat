import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/formatting/playback/movie_progress_value.dart';

void main() {
  for (final (filter, ahead, value) in [
    (ScareFilter.all, null, '30%'),
    (ScareFilter.all, 19, '30%, 19 jump scares ahead'),
    (ScareFilter.all, 1, '30%, 1 jump scare ahead'),
    (ScareFilter.all, 0, '30%, no jump scares ahead'),
    (ScareFilter.majorOnly, null, '30%'),
    (ScareFilter.majorOnly, 19, '30%, 19 major jump scares ahead'),
    (ScareFilter.majorOnly, 1, '30%, 1 major jump scare ahead'),
    (ScareFilter.majorOnly, 0, '30%, no major jump scares ahead'),
  ]) {
    test('#405 AC-7: $ahead ahead under ${filter.name} reads "$value"', () {
      expect(
        MovieProgressValue.of(0.3, scaresAhead: ahead, scareFilter: filter),
        value,
      );
    });
  }

  for (final (progress, percent) in [
    (0.325, '33%'),
    (-0.1, '0%'),
    (1.2, '100%'),
  ]) {
    test('#405 AC-7: a progress of $progress reads $percent', () {
      expect(
        MovieProgressValue.of(
          progress,
          scaresAhead: null,
          scareFilter: ScareFilter.all,
        ),
        percent,
      );
    });
  }
}
