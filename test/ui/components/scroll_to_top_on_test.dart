import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_to_top_on.dart';

final _position = find.byType(Scrollable);

ScrollPosition _positionOf(WidgetTester tester) =>
    tester.state<ScrollableState>(_position).position;

Future<void> _pump(WidgetTester tester, Listenable listenable) =>
    tester.pumpWidget(
      MaterialApp(
        home: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: ScrollToTopOn(
                listenable: listenable,
                child: const Text('Header'),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 5000)),
          ],
        ),
      ),
    );

ValueNotifier<int> _notifier() {
  final notifier = ValueNotifier(0);
  addTearDown(notifier.dispose);
  return notifier;
}

void main() {
  testWidgets('jumps to the top when notified, even with its child scrolled '
      'far away', (tester) async {
    final notifier = _notifier();
    await _pump(tester, notifier);
    _positionOf(tester).jumpTo(3000);
    await tester.pump();

    notifier.value++;

    expect(_positionOf(tester).pixels, 0);
  });

  testWidgets('follows only its newest listenable, and none once removed', (
    tester,
  ) async {
    final first = _notifier();
    final second = _notifier();
    await _pump(tester, first);
    await _pump(tester, second);
    _positionOf(tester).jumpTo(3000);

    first.value++;
    expect(_positionOf(tester).pixels, 3000);

    second.value++;
    expect(_positionOf(tester).pixels, 0);

    await tester.pumpWidget(const SizedBox());
    second.value++;
    expect(tester.takeException(), isNull);
  });
}
