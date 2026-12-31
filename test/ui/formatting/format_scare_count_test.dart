import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/formatting/jump_scares/format_scare_count.dart';

void main() {
  test('AC-7, #121 AC-2: zero reads as words, and only one is singular', () {
    expect(formatScareCount(0), 'No jump scares');
    expect(formatScareCount(1), '1 jump scare');
    expect(formatScareCount(2), '2 jump scares');
    expect(formatScareCount(12), '12 jump scares');
  });
}
