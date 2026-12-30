import 'package:flutter_test/flutter_test.dart';

void expectAll(String text, List<String> terms) {
  for (final term in terms) {
    expect(text, contains(term), reason: term);
  }
}

void expectNone(String text, List<String> terms) {
  for (final term in terms) {
    expect(text, isNot(contains(term)), reason: term);
  }
}
