import 'dart:convert';

import 'source_file.dart';

/// Reports design values hard-coded in widgets, which must come from the
/// token classes in `lib/ui/theme/` instead (`docs/ARCHITECTURE.md`, "Clean
/// code").
///
/// A line scan, so a literal routed through a local variable slips past and
/// review catches it; a literal inside a comment is flagged too.
final class DesignTokenCheck {
  const DesignTokenCheck();

  static const checkedFolder = 'ui/';
  static const tokenFolder = 'ui/theme/';
  static const widgetLibrary = 'package:material_ui/';

  static const _sizeArguments =
      'width|height|size|widthFactor|heightFactor|radius|blurRadius|'
      'spreadRadius|elevation|vertical|horizontal|top|bottom|left|right';

  static final _forbidden = [
    RegExp(r'\bColors\.'),
    RegExp(r'\bAppColors\.'),
    RegExp(r'''fontFamily\s*:\s*['"]'''),
    RegExp(r'\bColor\(\s*0x'),
    RegExp(r'\b(Linear|Radial|Sweep)Gradient\('),
    RegExp('\\b($_sizeArguments)\\s*:\\s*-?\\d'),
    RegExp(r'EdgeInsets\.\w+\(\s*-?\d'),
    RegExp(r'(Border)?Radius\.circular\(\s*-?\d'),
    RegExp(r'Offset\(\s*-?\d'),
    RegExp(r'\bconst\s+(double\s+|int\s+)?_?\w+\s*=\s*-?\d'),
  ];

  List<String> problemsIn(Iterable<SourceFile> files) => [
    for (final file in files.where(_isChecked)) ..._problemsInFile(file),
  ];

  /// Only widget files: a pure Dart helper such as a duration formatter has
  /// numeric constants that aren't design values.
  static bool _isChecked(SourceFile file) =>
      file.libPath.startsWith(checkedFolder) &&
      !file.libPath.startsWith(tokenFolder) &&
      file.importedPackages.any((uri) => uri.startsWith(widgetLibrary));

  Iterable<String> _problemsInFile(SourceFile file) {
    final lines = const LineSplitter().convert(file.source);
    return [
      for (var index = 0; index < lines.length; index++)
        if (_forbidden.any((pattern) => pattern.hasMatch(lines[index])))
          'lib/${file.libPath}:${index + 1}: ${lines[index].trim()}',
    ];
  }
}
