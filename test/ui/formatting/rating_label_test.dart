import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/formatting/movies/rating_label.dart';

void main() {
  for (final (certification, label) in [
    ('R', 'Rated R'),
    ('pg-13', 'Rated PG-13'),
    ('tv-ma', 'Rated TV-MA'),
    ('NR', 'Not rated'),
    ('nr', 'Not rated'),
    ('Nr', 'Not rated'),
  ]) {
    test('#407 AC-7: "$certification" reads "$label"', () {
      expect(RatingLabel.of(certification), label);
    });
  }
}
