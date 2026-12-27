import 'package:scaredy_cat/domain/scare_visibility.dart';

/// What the Movie screen reveals about jump scares in each phase. Spoiler-free
/// on and off are presets; later per-field settings override single values.
final class ScareVisibilityPolicy {
  const ScareVisibilityPolicy({
    required this.prep,
    required this.playback,
    required this.prepListStartsExpanded,
  });

  /// The one place that maps the spoiler-free setting to field values. The
  /// presets differ only in whether playback shows the next description.
  factory ScareVisibilityPolicy.preset({required bool isSpoilerFree}) =>
      ScareVisibilityPolicy(
        prep: _prep,
        playback: ScareVisibility(
          countdown: true,
          intensity: true,
          description: !isSpoilerFree,
          count: false,
          futureTimestamps: false,
        ),
        prepListStartsExpanded: false,
      );

  static const _prep = ScareVisibility(
    countdown: false,
    intensity: true,
    description: true,
    count: false,
    futureTimestamps: true,
  );

  final ScareVisibility prep;
  final ScareVisibility playback;
  final bool prepListStartsExpanded;
}
