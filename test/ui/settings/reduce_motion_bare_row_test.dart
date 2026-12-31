import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/settings/reduce_motion_override.dart';

import '../../fakes/gated_preference_store.dart';
import '../../fakes/in_memory_preference_store.dart';
import 'display_motion_harness.dart';

Future<GatedPreferenceStore> _loadedBareRow(
  WidgetTester tester, {
  bool? stored,
}) async {
  final store = GatedPreferenceStore();
  await pumpBareRow(tester, store);
  store.pendingReads.single.complete(stored);
  await tester.pump();
  return store;
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(reduceMotionOption(label));
  await tester.pump();
}

void main() {
  testWidgets('AC-20: a held remove that fails does not undo a newer Off', (
    tester,
  ) async {
    final store = await _loadedBareRow(tester, stored: true);

    await _tap(tester, autoOption);
    await _tap(tester, offOption);
    store.failWrite(0);
    store.pendingWrites[1].complete();
    await tester.pumpAndSettle();

    expect(selectedOption(tester), offOption);
    expect(store.written, [null, false]);
  });

  testWidgets('AC-20: a held write for On that fails does not undo a newer '
      'Auto', (tester) async {
    final store = await _loadedBareRow(tester);

    await _tap(tester, onOption);
    await _tap(tester, autoOption);
    store.failWrite(0);
    store.pendingWrites[1].complete();
    await tester.pumpAndSettle();

    expect(selectedOption(tester), autoOption);
    expect(store.written, [true, null]);
  });

  testWidgets('AC-21: rapid taps end on the last choice, stored', (
    tester,
  ) async {
    final store = await _loadedBareRow(tester);

    for (final label in [onOption, offOption, autoOption, onOption]) {
      await _tap(tester, label);
    }
    for (final write in store.pendingWrites) {
      write.complete();
    }
    await tester.pumpAndSettle();

    expect(selectedOption(tester), onOption);
    expect(store.written, [true, false, null, true]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-22: a tap during the load wins over the stored value', (
    tester,
  ) async {
    final store = GatedPreferenceStore();
    await pumpBareRow(tester, store);

    await _tap(tester, onOption);
    store.pendingWrites.single.complete();
    store.pendingReads.single.complete(false);
    await tester.pumpAndSettle();

    expect(selectedOption(tester), onOption);
  });

  testWidgets('AC-23: a failed read shows Auto with no error card', (
    tester,
  ) async {
    await pumpBareRow(tester, InMemoryPreferenceStore()..failReads = true);
    await tester.pumpAndSettle();

    expect(selectedOption(tester), autoOption);
    expect(find.text(SettingsSaveErrorCard.message.text), findsNothing);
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
}
