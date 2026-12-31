import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/formatting/movies/content_label_rows.dart';

const _more = ContentLabelRows.more;

/// Splits [names] with every character 10 wide and a gap of 5.
List<List<String>> _split(List<String> names, {double maxWidth = 100}) =>
    ContentLabelRows(
      maxWidth: maxWidth,
      gap: 5,
      widthOf: (text) => text.length * 10,
    ).split(names);

void main() {
  test('#394 AC-20: no names gives no rows', () {
    final rows = _split([]);

    expect(rows, isEmpty);
    expect(ContentLabelRows.leavesSomeOut(rows), isFalse);
  });

  test('#394 AC-20: names that exactly fill two rows all show', () {
    const names = ['aaaa', 'bbbb', 'cccc', 'dddd'];
    final rows = _split(names, maxWidth: 85);

    expect(rows, [
      ['aaaa', 'bbbb'],
      ['cccc', 'dddd'],
    ]);
    expect(ContentLabelRows.leavesSomeOut(rows), isFalse);
  });

  test('#394 AC-20: one unit over two rows ends the second with "…"', () {
    const names = ['aaaa', 'bbbb', 'cccc', 'dddd'];
    final rows = _split(names, maxWidth: 84);

    expect(rows, [
      ['aaaa'],
      ['bbbb', _more],
    ]);
    expect(ContentLabelRows.leavesSomeOut(rows), isTrue);
  });

  test('#394 AC-20: names are dropped from the end until "…" fits', () {
    const first = 'aaaaaaaaaa';

    expect(_split([first, 'bbb', 'ccc', 'dddd']), [
      [first],
      ['bbb', 'ccc', _more],
    ]);
    expect(_split([first, 'bbb', 'cccccc', 'ddd']), [
      [first],
      ['bbb', _more],
    ]);
    // Row 2 is exactly full with narrow names, so two of them must go.
    expect(
      ContentLabelRows(
        maxWidth: 100,
        gap: 0,
        widthOf: (text) => text == _more ? 30 : text.length * 10,
      ).split([first, 'bbbbbb', 'cc', 'dd', 'ee']),
      [
        [first],
        ['bbbbbb', _more],
      ],
    );
  });

  test('#394 AC-20: before a name that needs a whole row, "…" is alone', () {
    final rows = _split(['aaaa', 'bbbbbbbbbb', 'cccc']);

    expect(rows, [
      ['aaaa'],
      [_more],
    ]);
    expect(ContentLabelRows.leavesSomeOut(rows), isTrue);
  });

  test('#394 AC-20: a name wider than the row gets a row of its own', () {
    const wide = 'aaaaaaaaaaaaaaa';

    expect(_split([wide]), [
      [wide],
    ]);
    expect(_split([wide, wide]), [
      [wide],
      [wide],
    ]);
    expect(_split([wide, wide, wide]), [
      [wide],
      [_more],
    ]);
  });
}
