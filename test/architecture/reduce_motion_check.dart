import 'source_file.dart';

/// Reports files that read the platform's reduce-motion flag themselves
/// instead of through `AppMotion.duration` or `AppMotion.isReduced`, so an
/// in-app setting can override it once at the root (`docs/ARCHITECTURE.md`,
/// "Layers").
final class ReduceMotionCheck {
  const ReduceMotionCheck();

  static const helperFile = 'ui/theme/app_motion.dart';

  /// `MediaQuery.disableAnimationsOf(context)`, `MediaQuery.reduceMotionOf(
  /// context)` or a read of either field. Setting them, as in
  /// `copyWith(disableAnimations: true, reduceMotion: true)`, is allowed.
  static final _flagRead = RegExp(
    r'(disableAnimations|reduceMotion)Of\b|\.(disableAnimations|reduceMotion)\b',
  );

  List<String> problemsIn(Iterable<SourceFile> files) => [
    for (final file in files)
      if (file.libPath != helperFile && _flagRead.hasMatch(file.source))
        '${file.libPath} reads reduce motion; use AppMotion.duration or '
            'AppMotion.isReduced',
  ];
}
