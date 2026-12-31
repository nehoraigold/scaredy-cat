/// Splits content label names into the rows of tags that fit under a movie's
/// details, [maxRows] at most.
final class ContentLabelRows {
  const ContentLabelRows({
    required this.maxWidth,
    required this.gap,
    required this.widthOf,
  });

  static const maxRows = 2;

  /// The tag that ends the last row when some names are left out.
  static const more = '…';

  final double maxWidth;
  final double gap;

  /// The width of the tag with this text.
  final double Function(String text) widthOf;

  static bool leavesSomeOut(List<List<String>> rows) =>
      rows.isNotEmpty && rows.last.last == more;

  /// [names] in order. When they don't all fit, names are dropped from the
  /// end until [more] fits on the last row.
  List<List<String>> split(List<String> names) {
    final rows = _wrap(names);
    if (rows.length <= maxRows) return rows;
    final last = rows[maxRows - 1];
    while (last.isNotEmpty && !_fits([...last, more])) {
      last.removeLast();
    }
    return [
      ...rows.take(maxRows - 1),
      [...last, more],
    ];
  }

  // A name wider than a row still gets one: its tag scales it down.
  List<List<String>> _wrap(List<String> names) {
    final rows = <List<String>>[];
    for (final name in names) {
      if (rows.isNotEmpty && _fits([...rows.last, name])) {
        rows.last.add(name);
      } else {
        rows.add([name]);
      }
    }
    return rows;
  }

  bool _fits(List<String> row) {
    final tags = row.fold(0.0, (width, text) => width + widthOf(text));
    return tags + gap * (row.length - 1) <= maxWidth;
  }
}
