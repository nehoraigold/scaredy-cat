import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';

typedef _Override = MediaQueryData Function(MediaQueryData);

/// Pumps a widget that records what the helpers return in its context.
Future<(Duration fade, Duration zero, bool reduced)> _read(
  WidgetTester tester, {
  _Override? override,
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
  if (override != null) probe = _OverrideAbove(override, child: probe);
  await tester.pumpWidget(MediaQuery.fromView(view: tester.view, child: probe));
  return result;
}

class _OverrideAbove extends StatelessWidget {
  const _OverrideAbove(this.change, {required this.child});

  final _Override change;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      MediaQuery(data: change(MediaQuery.of(context)), child: child);
}

final _rootOverrides = <String, _Override>{
  'disableAnimations': (data) => data.copyWith(disableAnimations: true),
  'reduceMotion': (data) => data.copyWith(reduceMotion: true),
};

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

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-2: with $name on, every duration is zero', (tester) async {
      useReduceMotionSetting(tester, setting);

      final (fade, zero, reduced) = await _read(tester);

      expect(fade, Duration.zero);
      expect(zero, Duration.zero);
      expect(reduced, isTrue);
    });
  }

  for (final token in [AppMotion.quick, AppMotion.move, AppMotion.sheet]) {
    testWidgets('AC-5f (#220): the ${token.inMilliseconds} ms token is kept, '
        'and zero with reduce motion', (tester) async {
      Future<Duration> read() async {
        late Duration result;
        await tester.pumpWidget(
          MediaQuery.fromView(
            view: tester.view,
            child: Builder(
              builder: (context) {
                result = AppMotion.duration(context, token);
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        return result;
      }

      expect(await read(), token);
      useReduceMotionSetting(tester, reduceMotionSettings.values.first);
      expect(await read(), Duration.zero);
    });
  }

  for (final MapEntry(key: name, value: override) in _rootOverrides.entries) {
    testWidgets('AC-3: a $name override above a widget reduces motion', (
      tester,
    ) async {
      final (fade, _, reduced) = await _read(tester, override: override);

      expect(fade, Duration.zero);
      expect(reduced, isTrue);
    });
  }
}
