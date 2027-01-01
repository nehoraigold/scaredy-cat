/// The walkthrough's steps, in the order they show.
enum WalkthroughStep {
  warning,
  sync,
  spoilerFree;

  /// Null on the first step.
  WalkthroughStep? get previous => this == values.first ? null : _at(-1);

  /// Null on the last step.
  WalkthroughStep? get next => this == values.last ? null : _at(1);

  WalkthroughStep _at(int distance) => values[index + distance];
}
