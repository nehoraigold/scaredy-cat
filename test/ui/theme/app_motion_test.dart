import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// Pumps a widget that records what the helpers return in its context.
Future<(Duration fade, Duration zero, bool reduced)> _read(
  WidgetTester tester, {
  bool overrideReduced = false,
}) async {
  late (Duration, Duration, bool) result;
  Widget probe = Builder(
    builder: (context) {
      result = (
        AppMotion.duration(context, AppMotion.fade),
        AppMotion.duration(context, Duration.zero),
        AppMotion.isReduced(context),
      );
      return const SizedBox.shrink();
    },
  );
  if (overrideReduced) probe = _ReducedAbove(child: probe);
  await tester.pumpWidget(MediaQuery.fromView(view: tester.view, child: probe));
  return result;
}

class _ReducedAbove extends StatelessWidget {
  const _ReducedAbove({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child,
  );
}

void main() {
  test('rise is a third of slideOffset', () {
    expect(AppMotion.rise, AppMotion.slideOffset / 3);
  });

  testWidgets('AC-2: with reduce motion off, the token is kept', (
    tester,
  ) async {
    final (fade, zero, reduced) = await _read(tester);

    expect(fade, AppMotion.fade);
    expect(zero, Duration.zero);
    expect(reduced, isFalse);
  });

  testWidgets('AC-2: with reduce motion on, every duration is zero', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final (fade, zero, reduced) = await _read(tester);

    expect(fade, Duration.zero);
    expect(zero, Duration.zero);
    expect(reduced, isTrue);
  });

  testWidgets('AC-3: a MediaQuery override above a widget reduces motion', (
    tester,
  ) async {
    final (fade, _, reduced) = await _read(tester, overrideReduced: true);

    expect(fade, Duration.zero);
    expect(reduced, isTrue);
  });
}
