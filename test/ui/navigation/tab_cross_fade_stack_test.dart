import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/tab_cross_fade_stack.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'tab_motion_harness.dart';

Future<void> _pumpStack(
  WidgetTester tester, {
  required int selected,
  int count = 3,
  Map<int, VoidCallback> onTaps = const {},
}) => tester.pumpWidget(
  MaterialApp(
    home: TabCrossFadeStack(
      selectedIndex: selected,
      children: [
        for (var index = 0; index < count; index++)
          _Tab(index, onTap: onTaps[index] ?? () {}),
      ],
    ),
  ),
);

Finder _tab(int index, {bool skipOffstage = true}) =>
    find.text('Tab $index', skipOffstage: skipOffstage);

double _opacity(WidgetTester tester, int index) => tester
    .widget<Opacity>(
      find
          .ancestor(
            of: _tab(index, skipOffstage: false),
            matching: find.byType(Opacity),
          )
          .first,
    )
    .opacity;

class _Tab extends StatefulWidget {
  const _Tab(this.index, {required this.onTap});

  final int index;
  final VoidCallback onTap;

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  @override
  Widget build(BuildContext context) => Align(
    alignment: widget.index.isEven ? Alignment.topLeft : Alignment.bottomRight,
    child: TextButton(
      onPressed: widget.onTap,
      child: Text('Tab ${widget.index}'),
    ),
  );
}

void main() {
  testWidgets('E-4: at first build only the selected tab shows, at rest', (
    tester,
  ) async {
    await _pumpStack(tester, selected: 1);

    expect(_tab(1), findsOneWidget);
    expect(_opacity(tester, 1), 1);
    expect(_tab(0), findsNothing);
    expect(_tab(2), findsNothing);
    expect(await tester.pumpAndSettle(), 1, reason: 'no fade on startup');
  });

  testWidgets('AC-7: every tab keeps its state across switches, even when '
      'a switch is cut short', (tester) async {
    await _pumpStack(tester, selected: 0);
    final first = tester.state(find.byType(_Tab, skipOffstage: false).first);

    await _pumpStack(tester, selected: 1);
    await tester.pump(halfFade);
    await _pumpStack(tester, selected: 0);
    await tester.pumpAndSettle();
    await _pumpStack(tester, selected: 2);
    await tester.pumpAndSettle();
    await _pumpStack(tester, selected: 0);
    await tester.pumpAndSettle();

    expect(tester.state(find.byType(_Tab).first), same(first));
  });

  testWidgets('AC-8: mid-fade the outgoing tab ignores taps and the incoming '
      'one takes them', (tester) async {
    final taps = <int>[];
    await _pumpStack(
      tester,
      selected: 0,
      onTaps: {0: () => taps.add(0), 1: () => taps.add(1)},
    );

    await _pumpStack(
      tester,
      selected: 1,
      onTaps: {0: () => taps.add(0), 1: () => taps.add(1)},
    );
    await tester.pump(halfFade);
    await tester.tap(_tab(0), warnIfMissed: false);
    await tester.tap(_tab(1));

    expect(taps, [1]);
  });

  testWidgets('E-5: changing how many tabs there are shows the selected one '
      'and leaks no ticker', (tester) async {
    await _pumpStack(tester, selected: 0);
    await _pumpStack(tester, selected: 1);
    await tester.pump(halfFade);

    await _pumpStack(tester, selected: 1, count: 2);

    expect(tester.takeException(), isNull);
    expect(_tab(1), findsOneWidget);
    expect(_opacity(tester, 1), 1);
    expect(_tab(0), findsNothing);
  });

  testWidgets('E-6: removing the stack mid-fade leaves no ticker running', (
    tester,
  ) async {
    await _pumpStack(tester, selected: 0);
    await _pumpStack(tester, selected: 2);
    await tester.pump(halfFade);

    await tester.pumpWidget(const SizedBox());

    expect(tester.takeException(), isNull);
  });

  testWidgets('a fade lasts AppMotion.fade', (tester) async {
    await _pumpStack(tester, selected: 0);
    await _pumpStack(tester, selected: 1);

    await tester.pump(AppMotion.fade - const Duration(milliseconds: 1));
    expect(isBetween(_opacity(tester, 1), 0, 1), isTrue);
    expect(_tab(0), findsOneWidget);

    // An animation reports itself done only once time passes its duration.
    await tester.pump(const Duration(milliseconds: 2));
    expect(_opacity(tester, 1), 1);
    expect(_tab(0), findsNothing);
  });
}
