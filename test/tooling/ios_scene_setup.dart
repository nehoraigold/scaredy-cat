/// The `<dict>` stored under [key] in a plist, or null if [key] is missing.
String? plistDict(String plist, String key) {
  final keyAt = plist.indexOf('<key>$key</key>');
  if (keyAt < 0) return null;
  final openAt = plist.indexOf('<dict>', keyAt);
  var depth = 0;
  for (final tag in RegExp(r'<(/?)dict>').allMatches(plist, openAt)) {
    depth += tag.group(1)!.isEmpty ? 1 : -1;
    if (depth == 0) return plist.substring(openAt, tag.end);
  }
  return null;
}

/// The keys of a plist's root dictionary, in file order.
List<String> topLevelPlistKeys(String plist) {
  final keys = <String>[];
  var depth = 0;
  final tags = RegExp(r'<(/?)(?:dict|array)>|<key>([^<]*)</key>');
  for (final tag in tags.allMatches(plist)) {
    final key = tag.group(2);
    if (key == null) {
      depth += tag.group(1)!.isEmpty ? 1 : -1;
    } else if (depth == 1) {
      keys.add(key);
    }
  }
  return keys;
}

/// [xml] without whitespace, so indentation doesn't affect comparisons.
String withoutWhitespace(String xml) => xml.replaceAll(RegExp(r'\s+'), '');

/// The body of the first Swift function whose declaration contains
/// [signature], or null if there is none.
String? swiftFunctionBody(String source, String signature) {
  final signatureAt = source.indexOf(signature);
  if (signatureAt < 0) return null;
  final openAt = source.indexOf('{', signatureAt);
  var depth = 0;
  for (var index = openAt; index < source.length; index++) {
    if (source[index] == '{') depth++;
    if (source[index] == '}' && --depth == 0) {
      return source.substring(openAt + 1, index);
    }
  }
  return null;
}

/// The text of a `project.pbxproj` section, such as `PBXBuildFile`.
String pbxSection(String project, String name) {
  final start = project.indexOf('/* Begin $name section */');
  final end = project.indexOf('/* End $name section */');
  return start < 0 || end < 0 ? '' : project.substring(start, end);
}

/// The definition of the `project.pbxproj` object with [id], or '' if none.
String pbxObject(String project, String id) {
  final definition = _pbxDefinition(id).firstMatch(project);
  if (definition == null) return '';
  final start = definition.start;
  return project.substring(start, project.indexOf('\n\t\t};', start));
}

/// The ID of every object defined in a `project.pbxproj`, duplicates kept.
List<String> pbxObjectIds(String project) =>
    _pbxDefinition('[0-9A-F]{24}')
        .allMatches(project)
        .map((match) => match.group(1)!)
        .toList();

RegExp _pbxDefinition(String idPattern) =>
    RegExp('^\\t\\t($idPattern)\\b[^\\n]*= \\{', multiLine: true);
