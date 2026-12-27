import 'package:scaredy_cat/domain/scare_visibility.dart';

/// Reveals every field, for tests about something other than visibility.
const revealEverything = ScareVisibility(
  countdown: true,
  intensity: true,
  description: true,
  count: true,
  futureTimestamps: true,
);

/// [base] with the named fields replaced, for hand-built policies.
ScareVisibility visibilityWith(
  ScareVisibility base, {
  bool? countdown,
  bool? intensity,
  bool? description,
  bool? count,
  bool? futureTimestamps,
}) => ScareVisibility(
  countdown: countdown ?? base.countdown,
  intensity: intensity ?? base.intensity,
  description: description ?? base.description,
  count: count ?? base.count,
  futureTimestamps: futureTimestamps ?? base.futureTimestamps,
);
