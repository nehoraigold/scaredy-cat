import 'queue_samples.dart';

/// Issues that fill the WIP caps or wait outside them.
///
/// Each kind has its own range of numbers, so kinds can be combined.
abstract final class WipSamples {
  static const development = 'ready-for-dev';
  static const planningStages = [
    'needs-design',
    'needs-tech-plan',
    'needs-test-plan',
  ];

  /// An open issue that no cap counts, for others to depend on.
  static final blocker = QueueSamples.issue(1);

  static Map<String, Object?> parked(
    int number, {
    String stage = development,
    String? priority = 'P2',
    List<String> labels = const [],
    String body = '',
  }) => QueueSamples.issue(
    number,
    labels: ['parked:$stage', ?priority, ...labels],
    body: body,
  );

  /// Issues the developer has claimed.
  static List<Map<String, Object?>> claimed(int count) =>
      _numbered(200, count, ['in-progress']);

  /// Issues that wait for the developer.
  static List<Map<String, Object?>> waiting(int count) =>
      _numbered(300, count, [development]);

  static List<Map<String, Object?>> planning(String stage, int count) =>
      _numbered(400 + 100 * planningStages.indexOf(stage), count, [stage]);

  /// Every planning stage with [count] issues in it.
  static List<Map<String, Object?>> allPlanning(int count) => [
    for (final stage in planningStages) ...planning(stage, count),
  ];

  /// Issues in [stage] that nobody can work on, and the [blocker] one waits on.
  static List<Map<String, Object?>> heldBack(String stage) => [
    blocker,
    QueueSamples.issue(701, labels: [stage, 'needs-human']),
    QueueSamples.issue(702, labels: [stage, 'blocked']),
    QueueSamples.issue(703, labels: [stage], body: 'Depends on: #1'),
  ];

  static List<Map<String, Object?>> _numbered(
    int first,
    int count,
    List<String> labels,
  ) => [
    for (var i = 0; i < count; i++)
      QueueSamples.issue(first + i, labels: labels),
  ];
}
