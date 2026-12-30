import 'dart:io';

/// The design system as one text: `docs/DESIGN.md` and the files it links to.
String readDesignDocs() => [
  File('docs/DESIGN.md'),
  File('docs/design/components.md'),
  ..._screenDocs(),
].map((file) => file.readAsStringSync()).join('\n');

List<File> _screenDocs() =>
    Directory('docs/design/screens').listSync().whereType<File>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
