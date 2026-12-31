import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie_list_age.dart';

final _now = DateTime.utc(2026, 12, 29, 20);

bool _isStaleAt(Duration age) =>
    MovieListAge.isStale(savedAt: _now.subtract(age), now: _now);

void main() {
  test('AC-17: exactly 24 hours is stale', () {
    expect(_isStaleAt(const Duration(hours: 24)), isTrue);
  });

  test('AC-17: 24 hours minus a millisecond is not stale', () {
    expect(
      _isStaleAt(const Duration(hours: 24) - const Duration(milliseconds: 1)),
      isFalse,
    );
  });

  test('AC-17: a clock set back (negative age) is not stale', () {
    expect(_isStaleAt(const Duration(days: -3)), isFalse);
  });
}
