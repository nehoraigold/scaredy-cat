import 'package:scaredy_cat/ui/formatting/jump_scares/scare_noun.dart';

/// Formats [count] as "No jump scares", "1 jump scare" or "N jump scares",
/// the one wording the whole app uses for a number of scares.
String formatScareCount(int count) =>
    '${count == 0 ? 'No' : count} ${scareNoun(count)}';
