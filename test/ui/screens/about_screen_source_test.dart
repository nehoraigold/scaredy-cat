import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _aboutSource = File('lib/ui/screens/about_screen.dart')
    .readAsStringSync();

void main() {
  test('AC-8: the About screen hard-codes no color, font or number', () {
    expect(_aboutSource, isNot(contains('Color(')));
    // A word boundary, so the AppSurfaceColors token class doesn't match.
    expect(_aboutSource, isNot(matches(RegExp(r'\bColors\.'))));
    expect(_aboutSource, isNot(contains('fontFamily')));
    expect(_aboutSource, isNot(matches(RegExp(r'\b\d'))));
  });
}
