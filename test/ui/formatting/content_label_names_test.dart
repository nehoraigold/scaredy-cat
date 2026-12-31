import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/content_label.dart';
import 'package:scaredy_cat/ui/formatting/movies/content_label_names.dart';

void main() {
  test('#394 AC-33: every label has its own lowercase name', () {
    final names = ContentLabelNames.of(ContentLabel.values.toSet());

    expect(names, hasLength(ContentLabel.values.length));
    expect(names.toSet(), hasLength(names.length));
    for (final name in names) {
      expect(name.trim(), isNotEmpty);
      expect(name, name.toLowerCase());
    }
  });

  test('#394 AC-33: names come in enum order, whatever the set order', () {
    final inOrder = ContentLabelNames.of(ContentLabel.values.toSet());
    final reversed = ContentLabelNames.of(ContentLabel.values.reversed.toSet());

    expect(reversed, inOrder);
    expect(ContentLabelNames.of(const {}), isEmpty);
  });

  test('#394: screen readers hear a pause between names', () {
    expect(ContentLabelNames.spoken(['a', 'b c']), 'a, b c');
  });
}
