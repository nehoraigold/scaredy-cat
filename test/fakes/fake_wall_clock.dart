/// Wall-clock time the test moves by hand. Pass [call] as a `now` function.
class FakeWallClock {
  FakeWallClock([DateTime? start]) : current = start ?? defaultStart;

  static final defaultStart = DateTime.utc(2026, 12, 29, 20);

  DateTime current;

  DateTime call() => current;

  void advance(Duration by) => current = current.add(by);
}
