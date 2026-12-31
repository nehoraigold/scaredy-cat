import 'package:scaredy_cat/domain/movies/content_label.dart';
import 'package:scaredy_cat/ui/formatting/text/detail_separator.dart';

/// The words for a movie's [ContentLabel]s.
abstract final class ContentLabelNames {
  /// In the order [ContentLabel] declares them, whatever the set's order.
  static List<String> of(Set<ContentLabel> labels) => [
    for (final label in ContentLabel.values)
      if (labels.contains(label)) _name(label),
  ];

  /// [names] as screen readers hear them.
  static String spoken(List<String> names) =>
      names.join(DetailSeparator.spoken);

  static String _name(ContentLabel label) => switch (label) {
    ContentLabel.gore => 'gore',
  };
}
