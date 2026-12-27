import 'package:flutter_test/flutter_test.dart';

import '../fakes/three_scare_movie.dart';

/// On a screen showing [threeScareMovie]: no description except
/// [exceptDescriptions], no scare timestamp and no number of scares.
void expectNoSpoilers({Iterable<String> exceptDescriptions = const []}) {
  for (final description in threeScareDescriptions) {
    if (exceptDescriptions.contains(description)) continue;
    expect(find.text(description), findsNothing, reason: description);
  }
  for (final time in threeScareTimestamps) {
    expect(find.text(time), findsNothing, reason: time);
  }
  expect(find.textContaining('remaining'), findsNothing);
  // Counts of all, or of the scares left, in any of the obvious forms.
  for (final count in ['1', '2', '3']) {
    expect(find.text(count), findsNothing, reason: count);
    expect(find.textContaining('$count scare'), findsNothing, reason: count);
    expect(find.textContaining('$count jump'), findsNothing, reason: count);
  }
}
