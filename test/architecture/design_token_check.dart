import 'dart:convert';

import 'source_file.dart';

/// Reports design values hard-coded outside `lib/ui/theme/`: sizes, which
/// must come from its token classes, and colors that bypass the theme's
/// `AppLook` (`docs/ARCHITECTURE.md`, "Clean code").
///
/// A line scan, so a literal routed through a local variable slips past and
/// review catches it; a literal inside a comment is flagged too.
final class DesignTokenCheck {
  const DesignTokenCheck();

  static const widgetFolder = 'ui/';
  static const tokenFolder = 'ui/theme/';
  static const widgetLibrary = 'package:material_ui/';

  static const _sizeArguments =
      'width|height|size|widthFactor|heightFactor|radius|blurRadius|'
      'spreadRadius|elevation|vertical|horizontal|top|bottom|left|right';

  static final _colors = [
    RegExp(r'\bColors\.'),
    RegExp(r'\bApp(Colors|Palette|ColorScheme)\b'),
    RegExp(r'\bAppLook(\.standard\b|\()'),
    RegExp(
      r'\bApp(SurfaceColors|GlassColors|TimerColors|Gradients|Elevation)\(',
    ),
    RegExp(r'\bColor\(\s*0x'),
    RegExp(r'\bColor\.from'),
    RegExp(r'\bBoxShadow\('),
    RegExp(r'\b(Linear|Radial|Sweep)Gradient\('),
  ];

  static final _sizesAndFonts = [
    RegExp(r'''fontFamily\s*:\s*['"]'''),
    RegExp('\\b($_sizeArguments)\\s*:\\s*-?\\d'),
    RegExp(r'EdgeInsets\.\w+\(\s*-?\d'),
    RegExp(r'(Border)?Radius\.circular\(\s*-?\d'),
    RegExp(r'Offset\(\s*-?\d'),
    RegExp(r'\bconst\s+(double\s+|int\s+)?_?\w+\s*=\s*-?\d'),
  ];

  List<String> problemsIn(Iterable<SourceFile> files) => [
    for (final file in files)
      if (!file.libPath.startsWith(tokenFolder))
        ..._problemsInFile(file, [
          ..._colors,
          if (_isWidgetFile(file)) ..._sizesAndFonts,
        ]),
  ];

  /// Sizes are checked only here: a pure Dart helper such as a duration
  /// formatter has numeric constants that aren't design values.
  static bool _isWidgetFile(SourceFile file) =>
      file.libPath.startsWith(widgetFolder) &&
      file.importedPackages.any((uri) => uri.startsWith(widgetLibrary));

  Iterable<String> _problemsInFile(SourceFile file, List<RegExp> forbidden) {
    final lines = const LineSplitter().convert(file.source);
    return [
      for (var index = 0; index < lines.length; index++)
        if (forbidden.any((pattern) => pattern.hasMatch(lines[index])))
          'lib/${file.libPath}:${index + 1}: ${lines[index].trim()}',
    ];
  }
}
