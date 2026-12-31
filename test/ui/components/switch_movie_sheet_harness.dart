import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';

import 'component_harness.dart';

const playingTitle = 'Movie A';
const openSheetLabel = 'Open sheet';

final keepButton = find.widgetWithText(
  FilledButton,
  SwitchMovieSheet.keepLabel,
);
final switchButton = find.widgetWithText(
  OutlinedButton,
  SwitchMovieSheet.switchLabel,
);

/// Hosts a button that opens [SwitchMovieSheet] for [playingTitle], and
/// collects each answer [SwitchMovieSheet.show] gives.
class SwitchMovieSheetHost {
  final answers = <bool>[];

  Future<void> pump(
    WidgetTester tester, {
    Size? surface,
    double textScale = 1.0,
  }) async {
    await pumpComponent(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => unawaited(_show(context)),
          child: const Text(openSheetLabel),
        ),
      ),
      textScale: textScale,
    );
    if (surface != null) tester.view.physicalSize = surface;
    await tester.pump();
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text(openSheetLabel));
    await tester.pumpAndSettle();
  }

  Future<void> _show(BuildContext context) async {
    answers.add(
      await SwitchMovieSheet.show(context, playingTitle: playingTitle),
    );
  }
}
