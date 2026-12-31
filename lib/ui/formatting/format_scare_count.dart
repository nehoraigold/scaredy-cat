/// Formats [count] as "No jump scares", "1 jump scare" or "N jump scares",
/// the one wording the whole app uses for a number of scares.
String formatScareCount(int count) => switch (count) {
  0 => 'No jump scares',
  1 => '1 jump scare',
  _ => '$count jump scares',
};
