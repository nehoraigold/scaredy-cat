import 'package:flutter/foundation.dart';

/// One step a screen reader can take on a progress ring.
final class ProgressStep {
  const ProgressStep({required this.value, required this.onStep});

  /// What the ring would read after the step.
  final String value;
  final VoidCallback onStep;
}
