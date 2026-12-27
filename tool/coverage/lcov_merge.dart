final _sourceFile = RegExp(r'^SF:(.+)$');
final _lineData = RegExp(r'^DA:(\d+),(\d+)(,.*)?$');

/// One lcov report with a single `SF` record per source file, holding the
/// union of that file's `DA` lines with their hit counts summed across
/// [reports].
///
/// Merging rather than concatenating matters because `LcovSummary` counts
/// every `DA` record, so a file loaded by several test shards would otherwise
/// count several times. `LF`/`LH` are written from the merged lines. Malformed
/// `DA` lines are dropped, as `LcovSummary` does.
String mergeLcov(Iterable<String> reports) {
  final hitsBySource = <String, Map<int, int>>{};
  for (final report in reports) {
    _addReport(report, hitsBySource);
  }
  final output = StringBuffer();
  hitsBySource.forEach((source, hits) => _writeRecord(output, source, hits));
  return '$output';
}

void _addReport(String report, Map<String, Map<int, int>> hitsBySource) {
  Map<int, int>? current;
  for (final line in report.split('\n').map((line) => line.trim())) {
    final source = _sourceFile.firstMatch(line);
    if (source != null) {
      current = hitsBySource.putIfAbsent(source.group(1)!, () => {});
      continue;
    }
    final data = _lineData.firstMatch(line);
    if (current == null || data == null) continue;
    final lineNumber = int.parse(data.group(1)!);
    final hits = int.parse(data.group(2)!);
    current.update(lineNumber, (sum) => sum + hits, ifAbsent: () => hits);
  }
}

void _writeRecord(StringBuffer output, String source, Map<int, int> hits) {
  final lineNumbers = hits.keys.toList()..sort();
  output.writeln('SF:$source');
  for (final lineNumber in lineNumbers) {
    output.writeln('DA:$lineNumber,${hits[lineNumber]}');
  }
  output
    ..writeln('LF:${lineNumbers.length}')
    ..writeln('LH:${hits.values.where((count) => count > 0).length}')
    ..writeln('end_of_record');
}
