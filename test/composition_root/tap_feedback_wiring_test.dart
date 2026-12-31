import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';
import 'package:scaredy_cat/ui/app_shell.dart';

import '../fakes/recording_tap_feedback.dart';
import '../fakes/sample_movies.dart';
import '../ui/app_harness.dart';

String _source(String path) => File(path).readAsStringSync();

void main() {
  test('AC-10: the port is pure domain and the fake implements it', () {
    final TapFeedback fake = RecordingTapFeedback();

    expect(fake, isA<TapFeedback>());
    expect(
      _source('lib/domain/haptics/tap_feedback.dart'),
      isNot(contains('import')),
    );
  });

  test('AC-10, #455 AC-4: components take callbacks, not TapFeedback', () {
    final components = Directory('lib/ui/components')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    expect(components, isNotEmpty);
    for (final file in components) {
      expect(
        file.readAsStringSync(),
        isNot(contains('TapFeedback')),
        reason: file.path,
      );
    }
  });

  testWidgets('AC-11: the app provides the TapFeedback it was given', (
    tester,
  ) async {
    final app = AppHarness(SampleMovies.two);
    await app.pump(tester);

    final provided = tester.element(find.byType(AppShell)).read<TapFeedback>();

    expect(provided, same(app.tapFeedback));
  });

  test('EC-6: widget tests never use the real haptic', () {
    final widgetTests = Directory('test/ui')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    for (final file in widgetTests) {
      expect(
        file.readAsStringSync(),
        isNot(contains('HapticTapFeedback')),
        reason: file.path,
      );
    }
  });

  test('AC-11: the app factory wires the light haptic', () {
    expect(
      _source('lib/composition_root/scaredy_cat_app_factory.dart'),
      contains('tapFeedback: const HapticTapFeedback()'),
    );
  });
}
