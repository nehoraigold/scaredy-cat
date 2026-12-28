import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A direct call to the Movie constructor; `MovieRow(` or `buildMovie(` don't
/// match. Comments and strings count too, so keep the call out of them.
final _movieConstructorCall = RegExp(r'\bMovie\(');

/// Files allowed to call the constructor. A future unit test of Movie itself
/// belongs here.
const _exempt = {'test/fakes/movie_builder.dart'};

List<String> _constructorCallsIn(File file) {
  final path = file.path.replaceAll(r'\', '/');
  final lines = const LineSplitter().convert(file.readAsStringSync());
  return [
    for (var i = 0; i < lines.length; i++)
      if (_movieConstructorCall.hasMatch(lines[i])) '$path:${i + 1}',
  ];
}

void main() {
  test('AC-3: only buildMovie calls the Movie constructor under test/', () {
    final calls = [
      for (final file in Directory('test').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            !_exempt.contains(file.path.replaceAll(r'\', '/')))
          ..._constructorCallsIn(file),
    ];

    expect(
      calls,
      isEmpty,
      reason:
          'Build test movies with buildMovie from test/fakes/'
          'movie_builder.dart. A unit test of Movie itself may be added to '
          '_exempt in test/movie_builder_rules_test.dart.\n${calls.join('\n')}',
    );
  });

  test('AC-4: the guard matches the constructor and nothing else', () {
    const notCalls = ['MovieRow(', 'MovieScreen(', '_Movie(', 'buildMovie('];
    for (final source in notCalls) {
      expect(_movieConstructorCall.hasMatch(source), isFalse, reason: source);
    }
    // Split so this file doesn't trip its own guard.
    expect(
      _movieConstructorCall.hasMatch(
        'final m = Movie'
        '(',
      ),
      isTrue,
    );
  });
}
