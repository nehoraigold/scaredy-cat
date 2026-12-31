import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/motion/fade_rise_transition.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

const _label = 'Rising button';

final _button = find.byKey(const Key('child'));

/// Pumps a tappable child in a [FadeRiseTransition] driven by a fresh
/// controller at [value].
Future<AnimationController> _pump(
  WidgetTester tester, {
  double value = 0,
  VoidCallback? onTap,
  VoidCallback? onBuild,
}) async {
  final controller = AnimationController(
    vsync: tester,
    duration: AppMotion.fade,
    value: value,
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: Center(
        child: FadeRiseTransition(
          animation: controller,
          child: _Child(onTap: onTap ?? () {}, onBuild: onBuild),
        ),
      ),
    ),
  );
  return controller;
}

class _Child extends StatelessWidget {
  const _Child({required this.onTap, this.onBuild});

  final VoidCallback onTap;
  final VoidCallback? onBuild;

  @override
  Widget build(BuildContext context) {
    onBuild?.call();
    return TextButton(
      key: const Key('child'),
      onPressed: onTap,
      child: const Text(_label),
    );
  }
}

double _opacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find.ancestor(of: _button, matching: find.byType(Opacity)).first,
    )
    .opacity;

double _top(WidgetTester tester) => tester.getTopLeft(_button).dy;

void main() {
  testWidgets('AC-8: at 0 the child is hidden and a rise lower; at 1 at rest', (
    tester,
  ) async {
    final controller = await _pump(tester, value: 1);
    final restingTop = _top(tester);
    expect(_opacity(tester), 1);

    controller.value = 0;
    await tester.pump();

    expect(_opacity(tester), 0);
    expect(_top(tester) - restingTop, AppMotion.slideOffset / 3);
  });

  testWidgets('AC-9: in reverse it only fades, falling steadily to 0', (
    tester,
  ) async {
    final controller = await _pump(tester, value: 1);
    final restingTop = _top(tester);

    controller.reverse();
    var last = 1.0;
    for (var step = 0; step < 6; step++) {
      await tester.pump(AppMotion.fade ~/ 6);
      expect(_top(tester), restingTop);
      expect(_opacity(tester), lessThanOrEqualTo(last));
      last = _opacity(tester);
    }
    await tester.pumpAndSettle();
    expect(_opacity(tester), 0);
  });

  testWidgets('AC-10: a leaving child takes no taps and leaves semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    final controller = await _pump(tester, value: 1, onTap: () => taps++);

    controller.reverse();
    await tester.pump();

    expect(find.semantics.byLabel(_label), findsNothing);
    await tester.tap(_button, warnIfMissed: false);
    expect(taps, 0);
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  testWidgets('AC-11: an entering child at 0 is in semantics and tappable', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    final controller = await _pump(tester, onTap: () => taps++);

    controller.forward();
    await tester.pump();

    expect(find.semantics.byLabel(_label), findsOneWidget);
    await tester.tap(_button);
    expect(taps, 1);
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  testWidgets('AC-12: the child is not rebuilt on animation frames', (
    tester,
  ) async {
    var builds = 0;
    final controller = await _pump(tester, onBuild: () => builds++);

    controller.forward();
    await tester.pumpAndSettle();
    controller.reverse();
    await tester.pumpAndSettle();

    expect(builds, 1);
  });

  testWidgets('AC-24: disposing mid-animation throws nothing', (tester) async {
    final controller = await _pump(tester);
    controller.forward();
    await tester.pump(AppMotion.fade ~/ 2);

    await tester.pumpWidget(const SizedBox.shrink());
    controller.stop();

    expect(tester.takeException(), isNull);
  });
}
