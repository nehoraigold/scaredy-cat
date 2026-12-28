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

    test('allows setting the flag, as an in-app setting would', () {
      final file = plant(
        'ui/app.dart',
        'data.copyWith(disableAnimations: true)',
      );

      expect(_check.problemsIn([file]), isEmpty);
    });
  });
}
