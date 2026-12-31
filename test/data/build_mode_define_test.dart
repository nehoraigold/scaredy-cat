import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/build_info/build_mode_define.dart';
import 'package:scaredy_cat/domain/build_info/build_mode.dart';

void main() {
  test('AC-1: a blank BUILD_MODE is a release build', () {
    for (final raw in ['', '   ']) {
      expect(BuildModeDefine.parse(raw), BuildMode.release, reason: '"$raw"');
    }
  });

  test('AC-2: exactly "dev", after trimming, is a dev build', () {
    for (final raw in ['dev', ' dev ']) {
      expect(BuildModeDefine.parse(raw), BuildMode.dev, reason: '"$raw"');
    }
  });

  test('AC-3: any other value throws, naming BUILD_MODE', () {
    for (final raw in ['Dev', 'DEV', 'true', 'release', 'prod']) {
      expect(
        () => BuildModeDefine.parse(raw),
        throwsA(
          isA<ArgumentError>().having((e) => e.name, 'name', 'BUILD_MODE'),
        ),
        reason: raw,
      );
    }
  });
}
