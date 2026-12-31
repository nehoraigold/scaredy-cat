import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';

final _movie = movieWithScaresAt('The Haunting', [seconds(5)]);

/// What a screen reader announces for [node]: its label, or else the tooltip
/// that `IconButton.tooltip` puts in the semantics tree.
String _spokenName(SemanticsNode node) =>
    node.label.isNotEmpty ? node.label : node.tooltip;

final _iconButtons = find.byWidgetPredicate(
  (widget) => widget is IconButton || widget is GlassIconButton,
);

List<String> _iconButtonNames(WidgetTester tester) => [
  for (final button in _iconButtons.evaluate())
    _spokenName(tester.getSemantics(find.byWidget(button.widget))),
];

Future<void> _openMovie(WidgetTester tester) async {
  final app = AppHarness([_movie]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
}

void main() {
  testWidgets('AC-24: every icon button on the idle movie screen is labeled', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _openMovie(tester);

    final names = _iconButtonNames(tester);

    expect(names, isNotEmpty);
    expect(names, everyElement(isNotEmpty));
    semantics.dispose();
  });

  testWidgets('AC-24: every icon button while playing is labeled', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _openMovie(tester);

    await watchMovie(tester);

    final names = _iconButtonNames(tester);
    expect(names, everyElement(isNotEmpty));
    expect(names, contains(PlaybackControl.pauseLabel));
    semantics.dispose();
  });

  testWidgets('AC-24: the play/pause button reads Pause, then Play', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _openMovie(tester);
    await watchMovie(tester);

    await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
    await tester.pump();

    expect(_iconButtonNames(tester), contains(PlaybackControl.playLabel));
    expect(find.byTooltip(PlaybackControl.pauseLabel), findsNothing);
    semantics.dispose();
  });
}
