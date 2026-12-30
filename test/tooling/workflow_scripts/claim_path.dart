import 'claim_run.dart';
import 'queue_samples.dart';
import 'step_result.dart';

/// The two ways issue 5 can come up for a claim.
enum ClaimPath {
  queue(eventIssue: null),
  event(eventIssue: 5);

  const ClaimPath({required this.eventIssue});

  final int? eventIssue;

  /// On the event path, ready issue 9 waits in the queue, so a run that falls
  /// back to it shows.
  Future<StepResult> run(
    List<Map<String, Object?>> issues, {
    String wipLimit = '',
    List<Map<String, Object?>> pullRequests = const [],
    Set<String> failingCommands = const {},
  }) => runClaim(
    [...issues, if (this == event) QueueSamples.ready(9)],
    eventIssue: eventIssue,
    wipLimit: wipLimit,
    pullRequests: pullRequests,
    failingCommands: failingCommands,
  );
}
