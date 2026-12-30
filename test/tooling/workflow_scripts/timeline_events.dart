/// Events of an issue's or PR's timeline, with the fields GitHub's API gives
/// them.
abstract final class TimelineEvents {
  static const owner = 'the-owner';
  static const automation = 'github-actions[bot]';
  static const agent = 'claude[bot]';

  /// A reviewer agent requested changes.
  static final agentRound = labeled('changes-requested', by: agent);

  /// The owner requested changes in a GitHub review, which the workflow turned
  /// into the label.
  static final ownerReview = labeled('changes-requested', by: automation);

  static Map<String, Object?> labeled(String label, {String by = agent}) =>
      _labelEvent('labeled', label, by);

  static Map<String, Object?> unlabeled(String label, {String by = agent}) =>
      _labelEvent('unlabeled', label, by);

  static Map<String, Object?> commented(String body) => {
    'event': 'commented',
    'actor': {'login': agent},
    'user': {'login': agent},
    'body': body,
  };

  static Map<String, Object?> _labelEvent(
    String event,
    String label,
    String actor,
  ) => {
    'event': event,
    'actor': {'login': actor},
    'label': {'name': label},
  };
}
