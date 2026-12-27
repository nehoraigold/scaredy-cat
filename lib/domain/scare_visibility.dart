/// What one phase of the Movie screen may reveal about jump scares.
final class ScareVisibility {
  const ScareVisibility({
    required this.countdown,
    required this.intensity,
    required this.description,
    required this.count,
    required this.futureTimestamps,
  });

  /// The time left to the next scare.
  final bool countdown;

  /// Whether a scare is major, minor or unknown.
  final bool intensity;

  /// A scare's text. In prep it still stays behind a tap.
  final bool description;

  /// Any number of scares, such as summary tiles or "n remaining".
  final bool count;

  /// When later scares happen, such as the prep list.
  final bool futureTimestamps;
}
