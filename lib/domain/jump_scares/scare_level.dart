/// Roughly how many scares a movie has, for viewers who don't want the count.
enum ScareLevel {
  tame,
  moderate,
  relentless;

  static const int _moderateFrom = 6;
  static const int _relentlessFrom = 15;

  /// The level of a movie with [scareCount] scares, which is at least 1.
  static ScareLevel of(int scareCount) => switch (scareCount) {
    >= _relentlessFrom => relentless,
    >= _moderateFrom => moderate,
    _ => tame,
  };
}
