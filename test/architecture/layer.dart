/// The layers of `docs/ARCHITECTURE.md`, each with its folder under `lib/`.
enum Layer {
  domain('domain'),
  data('data'),
  application('application'),
  ui('ui'),
  compositionRoot('composition_root');

  const Layer(this.folder);

  /// The one file outside every folder, and part of the composition root.
  static const entryPoint = 'main.dart';

  static const package = 'scaredy_cat';

  final String folder;

  /// The layer of [libPath], a `/`-separated path relative to `lib/`, or null
  /// when it sits outside every layer folder.
  static Layer? ofPath(String libPath) {
    if (libPath == entryPoint) return compositionRoot;
    final segments = libPath.split('/');
    if (segments.length < 2) return null;
    return values.where((layer) => layer.folder == segments.first).firstOrNull;
  }

  /// The layer [uri] points into, or null for other packages and `dart:`.
  static Layer? ofUri(Uri uri) {
    final segments = uri.pathSegments;
    final isOwnPackage = uri.isScheme('package') && segments.first == package;
    if (!isOwnPackage) return null;
    return ofPath(segments.skip(1).join('/'));
  }
}
