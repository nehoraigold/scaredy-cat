import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

/// Sends [action] on the node [finder] matches the way the engine does, before
/// the next frame. Whatever closes on outside use hears it, unlike
/// `tester.semantics`.
void sendAction(
  WidgetTester tester,
  SemanticsFinder finder,
  SemanticsAction action, {
  Object? arguments,
}) => tester.platformDispatcher.onSemanticsActionEvent!(
  SemanticsActionEvent(
    type: action,
    nodeId: finder.evaluate().single.id,
    viewId: tester.view.viewId,
    arguments: arguments,
  ),
);

/// [sendAction], then settles.
Future<void> activate(
  WidgetTester tester,
  SemanticsFinder finder,
  SemanticsAction action, {
  Object? arguments,
}) async {
  sendAction(tester, finder, action, arguments: arguments);
  await tester.pumpAndSettle();
}
