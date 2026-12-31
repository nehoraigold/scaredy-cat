/// How far one tap on a skip arrow moves the timer. Saved by name.
enum SkipAmount {
  fiveSeconds(Duration(seconds: 5)),
  fifteenSeconds(Duration(seconds: 15)),
  thirtySeconds(Duration(seconds: 30));

  const SkipAmount(this.duration);

  final Duration duration;

  /// Until the viewer chooses another one.
  static const standard = fiveSeconds;
}
