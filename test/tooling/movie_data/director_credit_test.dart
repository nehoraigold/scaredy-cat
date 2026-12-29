import 'package:flutter_test/flutter_test.dart';

import '../../../tool/movie_data/director_credit.dart';

void main() {
  test('finds a full name in the credit', () {
    for (final (credit, directors) in [
      ('Ridley Scott', ['Ridley Scott']),
      ('Daniel Myrick & Eduardo Sánchez', ['Eduardo Sánchez']),
      ('Danny & Michael Philippou', ['Danny Philippou', 'Michael Philippou']),
      ('Demian Rugna', ['Demián Rugna']),
      ('Ángel Goméz Hernández', ['Ángel Gómez Hernández']),
      ('Paul W.S. Anderson', ['Paul W. S. Anderson']),
    ]) {
      expect(
        DirectorCredit.namesAny(credit, directors),
        isTrue,
        reason: credit,
      );
    }
  });

  test('rejects other people, partial names and missing names', () {
    for (final (credit, directors) in [
      ('Ridley Scott', ['Tony Scott']),
      ('Ridley Scottson', ['Ridley Scott']),
      ('Ridley Scott', <String>[]),
      ('Ridley Scott', ['']),
      ('', ['Ridley Scott']),
    ]) {
      expect(
        DirectorCredit.namesAny(credit, directors),
        isFalse,
        reason: '$credit / $directors',
      );
    }
  });
}
