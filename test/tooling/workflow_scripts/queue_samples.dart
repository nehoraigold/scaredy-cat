/// Issues and PRs, with only the fields the claim script reads.
abstract final class QueueSamples {
  static const queueLabel = 'ready-for-dev';

  /// An open issue in the queue that nothing holds back.
  static Map<String, Object?> ready(
    int number, {
    String? priority = 'P2',
    List<String> labels = const [],
    String state = 'OPEN',
    String body = '',
  }) => issue(
    number,
    labels: [queueLabel, ?priority, ...labels],
    state: state,
    body: body,
  );

  static Map<String, Object?> issue(
    int number, {
    List<String> labels = const [],
    String state = 'OPEN',
    String body = '',
  }) => {
    'number': number,
    'state': state,
    'labels': [
      for (final label in labels) {'name': label},
    ],
    'body': body,
  };

  static Map<String, Object?> pullRequest(
    int number, {
    String author = 'app/claude',
    String state = 'OPEN',
  }) => {
    'number': number,
    'state': state,
    'author': {'login': author},
  };

  static List<Map<String, Object?>> openAgentPrs(int count) => [
    for (var i = 0; i < count; i++) pullRequest(100 + i),
  ];
}
