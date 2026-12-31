import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/formatting/movies/format_runtime.dart';

Duration _hms(int hours, int minutes, [int seconds = 0]) =>
    Duration(hours: hours, minutes: minutes, seconds: seconds);

void main() {
  test('AC-1: hours and minutes', () {
    expect(formatRuntime(_hms(1, 52)), '1 h 52 min');
  });

  test('AC-2: exact hours leave out the minutes', () {
    expect(formatRuntime(_hms(2, 0)), '2 h');
    expect(formatRuntime(_hms(1, 0)), '1 h');
  });

  test('AC-3: under an hour shows minutes only', () {
    expect(formatRuntime(_hms(0, 45)), '45 min');
    expect(formatRuntime(const Duration(seconds: 60)), '1 min');
  });

  test('AC-4: seconds are truncated, not rounded up', () {
    expect(formatRuntime(_hms(1, 52, 59)), '1 h 52 min');
  });

  test('AC-5: under 1 minute throws ArgumentError', () {
    expect(
      () => formatRuntime(const Duration(seconds: 59)),
      throwsArgumentError,
    );
    expect(() => formatRuntime(Duration.zero), throwsArgumentError);
  });
}
