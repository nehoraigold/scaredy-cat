import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../architecture/source_file.dart';
import '../theme/contrast_ratio.dart';

final _sources = SourceFile.allUnder('lib');

Iterable<SourceFile> _components() =>
    _sources.where((file) => file.libPath.startsWith('ui/components/'));

void main() {
  test('AC-20: the new sizes stay at or above the spec tap targets', () {
    expect(AppSizes.actionButton, greaterThanOrEqualTo(56));
    expect(AppTimerLayout.skipButton, greaterThanOrEqualTo(56));
    expect(AppTimerLayout.playbackControl, greaterThanOrEqualTo(72));
  });

  test('AC-21: onPrimary on primary, the only pair used, reaches 4.5:1', () {
    final scheme = AppLook.standard.colorScheme;

    expect(
      contrastRatio(scheme.onPrimary, scheme.primary),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('AC-22: the components read no providers', () {
    expect(_components(), isNotEmpty);
    for (final file in _components()) {
      expect(file.source, isNot(contains('package:provider/')));
      expect(file.source, isNot(contains('context.watch')));
      expect(file.source, isNot(contains('context.read')));
    }
  });

  test('AC-18: the app title has no literal of its own', () {
    final app = _sources.singleWhere(
      (file) => file.libPath == 'composition_root/scaredy_cat_app.dart',
    );

    expect(app.source, isNot(contains("'ScaredyCat'")));
    expect(app.source, contains('title: appName'));
  });
}
