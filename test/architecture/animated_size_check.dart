import 'source_file.dart';

/// Reports files other than `ReducibleAnimatedSize` that build an
/// `AnimatedSize`, which asserts with the zero duration reduce motion asks
/// for (`docs/ARCHITECTURE.md`, "Layers").
final class AnimatedSizeCheck {
  const AnimatedSizeCheck();

  static const homeFile = 'ui/components/motion/reducible_animated_size.dart';

  static final _construction = RegExp(r'\bAnimatedSize\(');

  // Docs may name the widget, so only code counts.
  static final _comment = RegExp(r'//.*$|/\*[\s\S]*?\*/', multiLine: true);

  List<String> problemsIn(Iterable<SourceFile> files) => [
    for (final file in files)
      if (file.libPath != homeFile &&
          _construction.hasMatch(file.source.replaceAll(_comment, '')))
        '${file.libPath} builds an AnimatedSize; use ReducibleAnimatedSize',
  ];
}
