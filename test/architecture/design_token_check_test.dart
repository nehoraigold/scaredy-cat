import 'package:flutter_test/flutter_test.dart';

import 'design_token_check.dart';
import 'source_file.dart';
import 'temp_project.dart';

const _check = DesignTokenCheck();

/// The first line of every planted widget file, so source lines start at 2.
const _widgetImport = "import 'package:material_ui/material_ui.dart';\n";

const _forbiddenLines = [
  'color: Colors.red,',
  'color: AppColors.accent,',
  "fontFamily: 'X',",
  'fontFamily: "X",',
  'width: 300,',
  'height: 10,',
  'size: 48,',
  'radius: 4,',
  'widthFactor: 0.9,',
  'blurRadius: 8,',
  'spreadRadius: 2,',
  'elevation: 1,',
  'vertical: 100,',
  'horizontal: 20,',
  'top: 5,',
  'bottom: 5,',
  'left: 5,',
  'right: 5,',
  'padding: const EdgeInsets.all(20.0),',
  'padding: EdgeInsets.symmetric(vertical: 1),',
  'EdgeInsets.only(left: 2),',
  'borderRadius: BorderRadius.circular(20),',
  'Radius.circular(4),',
  'offset: const Offset(-3, 3),',
  'static const _iconSize = 48;',
  'const double _gap = 8.0;',
  'color: Color(0xFF9042F5),',
  'color: const Color(0x99000000),',
  'gradient: LinearGradient(colors: [a, b]),',
  'gradient: const RadialGradient(colors: [a, b]),',
  'gradient: SweepGradient(colors: [a, b]),',
];

const _allowedLines = [
  'padding: const EdgeInsets.all(AppSpacing.md),',
  'minHeight: AppSizes.actionButton,',
  'width: double.infinity,',
  'color: Theme.of(context).colorScheme.primary,',
  'final ColorScheme scheme = theme.colorScheme;',
  "static const message = 'Loading movies...';",
  'fontFamily: theme.textTheme.bodyLarge?.fontFamily,',
  'gradient: AppLook.of(context).gradients.primaryButton,',
  'final Gradient gradient;',
];

/// With no widget import, so the color rules don't depend on one.
const _checkedEverywhere = [
  'composition_root/a.dart',
  'application/a.dart',
  'ui/formatting/a.dart',
];

const _bypassLines = [
  'color: Colors.red,',
  'color: AppColors.accent,',
  'const AppPalette(accent: a);',
  'colorScheme: AppColorScheme.from(palette),',
  'color: AppLook.standard.surface.hairline,',
  'final look = AppLook(palette);',
  'final colors = AppSurfaceColors(palette);',
  'final colors = AppGlassColors(palette);',
  'final colors = AppTimerColors(palette);',
  'final gradients = AppGradients(palette);',
  'final elevation = AppElevation(palette);',
  'color: const Color(0xFF9042F5),',
  'color: Color.fromARGB(255, r, g, b),',
  'boxShadow: [BoxShadow(color: color)],',
  'gradient: LinearGradient(colors: [a, b]),',
];

const _lookLines = [
  'color: AppLook.of(context).surface.hairline,',
  'backgroundColor: AppSurfaceColors.sheetFill,',
  'shader: AppGradients.endFade(opaqueUntil: a, clearFrom: b),',
  'shape.shift(AppElevation.highlightOffset);',
  'theme: AppTheme.build(),',
];

void main() {
  late TempProject project;

  setUp(() => project = TempProject());
  tearDown(() => project.delete());

  SourceFile planted(String libPath, String source) => SourceFile(
    project.write('lib/$libPath', source),
    libRoot: project.libRoot,
  );

  /// The problems of a widget file at [libPath] whose body is [source].
  List<String> problemsOf(String libPath, String source) =>
      _check.problemsIn([planted(libPath, '$_widgetImport$source')]);

  test('AC-3b: each design literal in a widget file is reported', () {
    for (final line in _forbiddenLines) {
      final problems = problemsOf('ui/components/a.dart', line);

      expect(problems, hasLength(1), reason: line);
      expect(problems.single, 'lib/ui/components/a.dart:2: $line');
    }
  });

  test('AC-3b: named tokens and theme lookups pass', () {
    for (final line in _allowedLines) {
      expect(problemsOf('ui/screens/a.dart', line), isEmpty, reason: line);
    }
  });

  test('AC-3b and E-1: everything under lib/ui/theme/ is allowed', () {
    final source = _forbiddenLines.join('\n');

    expect(problemsOf('ui/theme/app_theme.dart', source), isEmpty);
  });

  test('AC-11: AppColors is reported outside lib/ui/theme/ only', () {
    const line = 'color: AppColors.surface,';

    expect(problemsOf('ui/components/a.dart', line), [
      'lib/ui/components/a.dart:2: $line',
    ]);
    expect(problemsOf('ui/theme/app_color_scheme.dart', line), isEmpty);
  });

  test('AC-3b: sizes outside lib/ui/ are not checked', () {
    const source = 'const delay = Duration(seconds: 5);\nconst _max = 3;';

    expect(problemsOf('application/a.dart', source), isEmpty);
    expect(problemsOf('data/a.dart', 'width: 300,'), isEmpty);
  });

  test('#541 AC-15: a color that bypasses the look is reported in every '
      'lib/ file outside lib/ui/theme/', () {
    for (final line in _bypassLines) {
      for (final libPath in _checkedEverywhere) {
        expect(_check.problemsIn([planted(libPath, line)]), [
          'lib/$libPath:1: $line',
        ], reason: '$line in $libPath');
      }
      expect(problemsOf('ui/theme/a.dart', line), isEmpty, reason: line);
    }
  });

  test('#541 AC-15: reading the look and its constants passes', () {
    for (final line in _lookLines) {
      for (final libPath in _checkedEverywhere) {
        expect(problemsOf(libPath, line), isEmpty, reason: line);
      }
    }
  });

  test('E-2: no files and an empty lib/ui/ give no problems', () {
    expect(_check.problemsIn(const []), isEmpty);
    expect(problemsOf('ui/empty.dart', ''), isEmpty);
    expect(_check.problemsIn([planted('ui/blank.dart', '')]), isEmpty);
  });

  test('a pure Dart helper under lib/ui/ is not a widget file', () {
    final helper = planted('ui/formatting/f.dart', 'const _width = 2;');

    expect(_check.problemsIn([helper]), isEmpty);
  });

  test('E-3: a problem names its line, and comments are checked too', () {
    final problems = problemsOf('ui/a.dart', 'class A {}\n\n  // width: 300\n');

    expect(problems, ['lib/ui/a.dart:4: // width: 300']);
  });

  test('E-4: several problems in one file are all reported', () {
    final problems = problemsOf(
      'ui/a.dart',
      'width: 300,\nheight: AppSizes.x,\ncolor: Colors.red,\n',
    );

    expect(problems, hasLength(2));
    expect(problems.first, startsWith('lib/ui/a.dart:2:'));
    expect(problems.last, startsWith('lib/ui/a.dart:4:'));
  });
}
