import 'ios_scene_setup.dart';

final _objectId = RegExp(r'\b[0-9A-F]{24}\b');
final _quotedString = RegExp(r'"(?:[^"\\]|\\.)*"');

/// Every object ID a `project.pbxproj` references but never defines, which
/// is what a hand edit leaves behind when it misses a reference.
Set<String> danglingPbxIds(String project) {
  final defined = pbxObjectIds(project).toSet();
  return _objectId
      .allMatches(project)
      .map((match) => match.group(0)!)
      .where((id) => !defined.contains(id))
      .toSet();
}

/// Whether every brace and parenthesis outside quoted strings is closed.
bool hasBalancedPbxBrackets(String project) {
  final code = project.replaceAll(_quotedString, '""');
  return _isBalanced(code, '{', '}') && _isBalanced(code, '(', ')');
}

bool _isBalanced(String code, String open, String close) {
  var depth = 0;
  for (final char in code.split('')) {
    if (char == open) depth++;
    if (char == close && --depth < 0) return false;
  }
  return depth == 0;
}
