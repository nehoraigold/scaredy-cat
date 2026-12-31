import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/formatting/text/detail_separator.dart';

void main() {
  test('AC-14: the visible and spoken separators keep their text', () {
    expect(DetailSeparator.visible, ' · ');
    expect(DetailSeparator.spoken, ', ');
  });
}
