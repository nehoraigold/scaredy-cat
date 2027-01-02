import 'package:flutter_test/flutter_test.dart';

import 'reduce_motion_check.dart';
import 'source_file.dart';
import 'temp_project.dart';

const _check = ReduceMotionCheck();

void main() {
  late TempProject project;

  setUp(() => project = TempProject());
  tearDown(() => project.delete());

  SourceFile plant(String libPath, String body) => SourceFile(
    project.write('lib/$libPath', 'final x = $body;\n'),
    libRoot: project.libRoot,
  );

  group('AC-1: the reduce-motion check', () {
    for (final read in [
      'MediaQuery.disableAnimationsOf(context)',
      'MediaQuery.of(context).disableAnimations',
      'MediaQuery.maybeOf(context)?.disableAnimations',
      'MediaQuery.reduceMotionOf(context)',
      'MediaQuery.of(context).reduceMotion',
      'MediaQuery.maybeOf(context)?.reduceMotion',
    ]) {
      test('rejects $read outside AppMotion', () {
        final file = plant('ui/components/widget.dart', read);

        expect(_check.problemsIn([file]), [
          contains('ui/components/widget.dart'),
        ]);
      });
    }

    test('allows the read in AppMotion itself', () {
      final file = plant(
        ReduceMotionCheck.helperFile,
        'MediaQuery.disableAnimationsOf(context)',
      );

      expect(_check.problemsIn([file]), isEmpty);
    });

    test('#555: allows only the override\'s super read, and only in the '
        'animation limit binding', () {
      const phoneValue = 'super.disableAnimations';
      const binding = ReduceMotionCheck.bindingFile;

      expect(_check.problemsIn([plant(binding, phoneValue)]), isEmpty);
      for (final (path, read) in [
        (binding, '$phoneValue || MediaQuery.of(context).disableAnimations'),
        ('data/device/other_binding.dart', phoneValue),
      ]) {
        expect(_check.problemsIn([plant(path, read)]), [contains(path)]);
      }
    });

    for (final write in [
      'data.copyWith(disableAnimations: true)',
      'data.copyWith(reduceMotion: true)',
    ]) {
      test('allows setting a flag, as an in-app setting would: $write', () {
        final file = plant('ui/app.dart', write);

        expect(_check.problemsIn([file]), isEmpty);
      });
    }
  });
}
