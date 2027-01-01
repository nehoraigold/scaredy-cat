import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/docked_actions_frame.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

import '../fake_system_insets.dart';

const _phone = Size(360, 640);
const _headerKey = Key('header');
const _contentKey = Key('content');
const _actionsKey = Key('actions');

final _header = find.byKey(_headerKey);
final _content = find.byKey(_contentKey);
final _actions = find.byKey(_actionsKey);

Widget _box(Key key, {required double height}) =>
    SizedBox(key: key, height: height);

/// Pumps the frame on a phone with a home indicator, with [contentHeight] of
/// content over 126 dp of buttons.
Future<void> _pumpFrame(
  WidgetTester tester, {
  required double contentHeight,
}) async {
  tester.view
    ..physicalSize = _phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  fakeSystemInsets(tester, top: 47, homeIndicator: 34);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.build(),
      home: DockedActionsFrame(
        header: _box(_headerKey, height: 48),
        content: _box(_contentKey, height: contentHeight),
        actions: _box(_actionsKey, height: 126),
      ),
    ),
  );
}

void main() {
  testWidgets('#547: the header starts under the status bar, over the content, '
      'and the actions sit closer to the sides', (tester) async {
    await _pumpFrame(tester, contentHeight: 100);

    expect(tester.getTopLeft(_header), const Offset(20, 47 + 13));
    expect(tester.getRect(_content), const Rect.fromLTWH(20, 108, 320, 100));
    expect(tester.getRect(_actions).left, 16);
    expect(tester.getRect(_actions).width, _phone.width - 2 * 16);
  });

  testWidgets('#547: long content scrolls with its header, behind the actions, '
      'until its end is clear of them', (tester) async {
    await _pumpFrame(tester, contentHeight: 2000);
    final actions = tester.getRect(_actions);

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -5000),
    );
    await tester.pumpAndSettle();

    expect(tester.getBottomLeft(_content).dy, actions.top - 20);
    expect(tester.getBottomLeft(_header).dy, lessThan(0));
    expect(tester.getRect(_actions), actions);
  });
}
