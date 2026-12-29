/// How many loading dots show after a number of steps: all of them first,
/// then 0, 1, 2, 3 and around again.
abstract final class LoadingDotsCycle {
  static const dotCount = 3;

  static int visibleAfter(int steps) => (dotCount + steps) % (dotCount + 1);
}
