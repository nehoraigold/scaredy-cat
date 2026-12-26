import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _lastingRule =
    'The logo is drawn only by ScaredyCatLogo, the only file that imports '
    'flutter_svg, from the bundled assets/logo/ SVG that LogoExpression '
    'names, and it is always decorative; app icons are generated from '
    'tool/app_icon/ with flutter_launcher_icons and never edited by hand '
    '(why: #159).';

void main() {
  test('#159 AC-20: DESIGN.md documents the logo rules and tokens', () {
    final design = File('docs/DESIGN.md').readAsStringSync();

    expect(design, isNot(contains('no logo yet')));
    for (final term in [
      '## Logo',
      'ScaredyCatLogo',
      'logoMark',
      'logoHero',
      'decorative',
      'App icon',
    ]) {
      expect(design, contains(term));
    }
  });

  test('#169 AC-9: DESIGN.md bundles the no-fur logo on background only', () {
    final design = File('docs/DESIGN.md').readAsStringSync();
    final logo = design.substring(
      design.indexOf('## Logo'),
      design.indexOf('## Tokens'),
    );

    expect(logo, contains('no-fur'));
    expect(logo, contains('`background`'));
    expect(design, isNot(contains('_fur_chin')));
  });

  test('#159 AC-20: ARCHITECTURE.md has the lasting rule', () {
    expect(
      File('docs/ARCHITECTURE.md').readAsStringSync(),
      contains(_lastingRule),
    );
  });
}
