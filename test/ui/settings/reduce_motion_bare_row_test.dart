import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/reduce_motion_preference.dart';
import 'package:scaredy_cat/ui/components/settings_switch.dart';
import 'package:scaredy_cat/ui/settings/reduce_motion_override.dart';
import 'package:scaredy_cat/ui/settings/reduce_motion_row.dart';

import '../../fakes/gated_preference_store.dart';
import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/reduce_motion_settings.dart';
import 'display_motion_harness.dart';

final _track = find.descendant(
  of: find.byType(SettingsSwitch),
  matching: find.byType(AnimatedContainer),
);
final _thumb = find.descendant(of: _track, matching: find.byType(Container));

/// How far the thumb sits from the track's left edge.
double _thumbLeft(WidgetTester tester) =>
    tester.getTopLeft(_thumb.last).dx - tester.getTopLeft(_track).dx;

void main() {
  testWidgets('E-5: rapid taps with saves pending end on the last tap', (
    tester,
  ) async {
    final store = GatedPreferenceStore();
    await pumpBareRow(tester, store);
    store.pendingReads.single.complete(null);
    await tester.pump();

    for (var tap = 0; tap < 5; tap++) {
      await tester.tap(find.text(ReduceMotionRow.title));
      await tester.pump();
    }
    for (final write in store.pendingWrites) {
      write.complete();
    }
    await tester.pumpAndSettle();

    expect(switchValue(tester), isTrue);
    expect(store.written, [true, false, true, false, true]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('E-6: before the load returns the switch shows the phone, with '
      'no loading indicator, then the stored choice', (tester) async {
    useReduceMotionSetting(tester, reduceMotionSettings.values.first);
    final store = GatedPreferenceStore();
    await pumpBareRow(tester, store);

    expect(switchValue(tester), isTrue);
    expect(find.byType(ProgressIndicator), findsNothing);

    store.pendingReads.single.complete(false);
    await tester.pumpAndSettle();

    expect(switchValue(tester), isFalse);
  });

  testWidgets('E-7: with a null child the override renders, and untouched it '
      'passes the platform MediaQuery through unchanged', (tester) async {
    const platform = MediaQueryData(
      textScaler: TextScaler.linear(1.5),
      padding: EdgeInsets.only(top: 24, bottom: 34),
    );
    late MediaQueryData seen;
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ReduceMotionPreference(InMemoryPreferenceStore()),
        child: MediaQuery(
          data: platform,
          child: Column(
            children: [
              const ReduceMotionOverride(child: null),
              ReduceMotionOverride(
                child: Builder(
                  builder: (context) {
                    seen = MediaQuery.of(context);
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(seen, platform);
  });

  testWidgets('E-8: in right-to-left text turning on moves the thumb left, '
      'to its end, and the row still toggles', (tester) async {
    await pumpBareRow(
      tester,
      InMemoryPreferenceStore(),
      textDirection: TextDirection.rtl,
    );
    await tester.pump();
    final offLeft = _thumbLeft(tester);

    await tester.tap(find.text(ReduceMotionRow.title));
    await tester.pumpAndSettle();

    expect(switchValue(tester), isTrue);
    expect(_thumbLeft(tester), lessThan(offLeft));
  });
}
