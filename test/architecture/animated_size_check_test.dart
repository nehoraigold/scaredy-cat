import 'package:flutter_test/flutter_test.dart';

import 'animated_size_check.dart';
import 'source_file.dart';
import 'temp_project.dart';

const _check = AnimatedSizeCheck();

void main() {
  late TempProject project;

  setUp(() => project = TempProject());
  tearDown(() => project.delete());

  SourceFile plant(String libPath, String source) => SourceFile(
    project.write('lib/$libPath', source),
    libRoot: project.libRoot,
  );

  group('#243 AC-12: the AnimatedSize check', () {
    for (final code in [
      'final x = AnimatedSize(duration: d, child: c);',
      'Widget build(c) => AnimatedSize(\n  duration: d,\n  child: c,\n);',
      'final x = foo(); final y = AnimatedSize(child: c); // a comment',
    ]) {
      test('rejects ${code.split('\n').first} outside its home', () {
        final file = plant('ui/components/widget.dart', code);

        expect(_check.problemsIn([file]), [
          contains('ui/components/widget.dart'),
        ]);
      });
    }

    test('allows it in ReducibleAnimatedSize itself', () {
      final file = plant(
        AnimatedSizeCheck.homeFile,
        'final x = AnimatedSize(duration: d, child: c);',
      );

      expect(_check.problemsIn([file]), isEmpty);
    });

    for (final comment in [
      '// AnimatedSize( asserts with a zero duration.',
      '/// An enclosing AnimatedSize(...) carries the height.',
      'final x = 1; // Not an AnimatedSize( here.',
      '/* AnimatedSize(\n  duration: d,\n) */',
    ]) {
      test('allows a mention in a comment: ${comment.split('\n').first}', () {
        final file = plant('ui/components/widget.dart', comment);

        expect(_check.problemsIn([file]), isEmpty);
      });
    }

    test('allows names that only end in AnimatedSize', () {
      final file = plant(
        'ui/components/widget.dart',
        'final x = ReducibleAnimatedSize(duration: d, child: c);',
      );

      expect(_check.problemsIn([file]), isEmpty);
    });
  });
}
