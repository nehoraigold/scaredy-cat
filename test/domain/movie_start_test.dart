import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/playback/movie_start.dart';

import '../fakes/scare_at.dart';

void main() {
  final now = DateTime.utc(2026, 12, 29, 20);

  test('the start stays put while the movie and the wall clock run on', () {
    final start = MovieStart.of(seconds(60), now: now);

    expect(start, now.subtract(seconds(60)));
    expect(MovieStart.of(seconds(90), now: now.add(seconds(30))), start);
  });

  test('a shift below one second either way is the same start', () {
    const justBelow = Duration(milliseconds: 999);

    expect(MovieStart.isSame(now, now.add(justBelow)), isTrue);
    expect(MovieStart.isSame(now, now.subtract(justBelow)), isTrue);
    expect(MovieStart.isSame(now, now.add(seconds(1))), isFalse);
    expect(MovieStart.isSame(now, now.subtract(seconds(1))), isFalse);
  });
}
