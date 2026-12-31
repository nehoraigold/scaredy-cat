import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';
import 'package:scaredy_cat/composition_root/setting_provider.dart';

import '../fakes/read_recording_preference_store.dart';

const _key = 'tracked_setting';

class _TrackedSetting extends StoredChoice<bool> {
  _TrackedSetting(super.store)
    : super(key: _key, format: PreferenceFormat.onOff);

  bool isDisposed = false;

  @override
  void dispose() {
    isDisposed = true;
    super.dispose();
  }
}

Widget _provided(
  ReadRecordingPreferenceStore store, {
  Widget child = const SizedBox(),
}) => MultiProvider(
  providers: [SettingProvider.of(_TrackedSetting.new, store: store)],
  child: child,
);

/// Shows the setting's choice, and rebuilds when it changes.
class _Watcher extends StatelessWidget {
  const _Watcher();

  @override
  Widget build(BuildContext context) => Text(
    '${context.watch<_TrackedSetting>().choice}',
    textDirection: TextDirection.ltr,
  );
}

_TrackedSetting _read(WidgetTester tester) =>
    tester.element(find.byType(_Watcher)).read<_TrackedSetting>();

void main() {
  testWidgets('#494 AC-1: by default the store is read only when something '
      'watches the setting', (tester) async {
    final store = ReadRecordingPreferenceStore();
    await store.writeBool(_key, value: true);

    await tester.pumpWidget(_provided(store));
    await tester.pump();

    expect(store.readKeys, isEmpty);
  });

  testWidgets('#494 AC-1: every watcher rebuilds with the saved choice, which '
      'is read once', (tester) async {
    final store = ReadRecordingPreferenceStore();
    await store.writeBool(_key, value: true);

    await tester.pumpWidget(
      _provided(store, child: const Column(children: [_Watcher(), _Watcher()])),
    );
    expect(find.text('null'), findsNWidgets(2));
    await tester.pump();

    expect(find.text('true'), findsNWidgets(2));
    expect(store.readKeys, [_key]);
  });

  testWidgets('#494 AC-2: when not lazy, the setting is read once with no '
      'reader', (tester) async {
    final store = ReadRecordingPreferenceStore();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          SettingProvider.of(_TrackedSetting.new, store: store, lazy: false),
        ],
        child: const SizedBox(),
      ),
    );
    await tester.pump();

    expect(store.readKeys, [_key]);
  });

  testWidgets('#494 AC-3: a failed read throws nothing and leaves no choice', (
    tester,
  ) async {
    final store = ReadRecordingPreferenceStore()..failReads = true;

    await tester.pumpWidget(_provided(store, child: const _Watcher()));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(store.readKeys, [_key]);
    expect(_read(tester).choice, isNull);
  });

  testWidgets('#494 AC-4: unmounting disposes the setting', (tester) async {
    final store = ReadRecordingPreferenceStore();
    await tester.pumpWidget(_provided(store, child: const _Watcher()));
    final setting = _read(tester);
    expect(setting.isDisposed, isFalse);

    await tester.pumpWidget(const SizedBox());

    expect(setting.isDisposed, isTrue);
  });
}
