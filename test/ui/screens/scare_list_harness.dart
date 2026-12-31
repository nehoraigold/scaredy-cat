import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/scare_list_card.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../one_line_text.dart';
import '../scare_row_probe.dart';
import 'bottom_fade_harness.dart' show usePhone;
import 'movie_page_harness.dart';

/// Opens [mixedMovie]'s page on a [width] wide phone at [textScale], with its
/// scare list open.
Future<void> openMixedList(
  WidgetTester tester, {
  required double width,
  required double textScale,
  bool spoilerFree = false,
}) async {
  usePhone(tester, Size(width, 640), textScale: textScale);
  await openMoviePage(tester, mixedMovie, spoilerFree: spoilerFree);
  if (!spoilerFree) return;
  await tester.ensureVisible(listHeader);
  await tester.pumpAndSettle();
  await tapListHeader(tester);
}

/// [mixedMovie]'s open scare list alone, inset like on its page.
Widget mixedListCard({required bool showsTimes}) => SingleChildScrollView(
  padding: const EdgeInsets.all(AppSpacing.screenEdge),
  child: ScareListCard(
    mixedMovie.jumpScares,
    showsTimes: showsTimes,
    startsOpen: true,
  ),
);

/// Scrolls the row of [type] into view and returns its probe.
Future<ScareRowProbe> showScareRow(WidgetTester tester, String type) async {
  final row = ScareRowProbe(tester, type);
  await tester.ensureVisible(row.tile);
  await tester.pumpAndSettle();
  return row;
}

/// Checks that [row]'s type and [time] are whole, between its glyph and
/// chevron, and inside it.
void expectNothingCutOff(WidgetTester tester, ScareRowProbe row, String time) {
  for (final text in [row.type, time]) {
    expect(isWholeOnOneLine(tester, row.text(text)), isTrue, reason: text);
    final rect = row.rectOf(text);
    expect(rect.left, greaterThanOrEqualTo(row.glyphRect.right));
    expect(rect.right, lessThanOrEqualTo(row.chevronRect.left));
    expect(rect.top, greaterThanOrEqualTo(row.rowRect.top));
    expect(rect.bottom, lessThanOrEqualTo(row.rowRect.bottom));
  }
}
