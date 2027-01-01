import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/diagnostics/crash_cutoff.dart';
import 'package:scaredy_cat/data/diagnostics/android_crash_source.dart';
import 'package:scaredy_cat/data/diagnostics/ios_crash_source.dart';
import 'package:scaredy_cat/data/diagnostics/native_crash_report_builder.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/diagnostics/native_crash_source.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';

import '../application/crash_reports_rig.dart';
import '../fakes/fake_crash_channel.dart';
import '../fakes/fake_wall_clock.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/ios_call_stacks.dart';
import '../fakes/saved_and_sent.dart';

const _secret = 'jane-tmdb-11';
final _cutoff = DateTime.utc(2026, 12, 1);
final _crashedAt = DateTime.utc(2026, 12, 24, 20, 15, 42, 123);

/// Everything the system may say about a crash that must stay on the phone.
const _secretFields = {
  'description': _secret,
  'trace': _secret,
  'exceptionReason': _secret,
  'terminationReason': _secret,
  'virtualMemoryRegionInfo': _secret,
  'metaData': {'deviceType': _secret, 'osVersion': _secret},
  'address': _secret,
};

const _reportKeys = {
  'kind', 'name', 'library', 'action', 'frames', //
  'platform', 'version', 'build', 'commit',
};

NativeCrashReportBuilder _builder(String platform) => NativeCrashReportBuilder(
  platform: platform,
  build: const BuildInfo(versionName: '1.2.3', buildNumber: 7),
);

/// A rig whose crash can't be delivered, so it stays in the saved queue.
Future<CrashReportsRig> _offlineRig(
  NativeCrashSource Function(PreferenceStore store) createSource,
) async {
  final store = InMemoryPreferenceStore({
    CrashCutoff.key: _cutoff.microsecondsSinceEpoch,
  });
  final rig = CrashReportsRig(
    store,
    wallClock: FakeWallClock(),
    crashSource: createSource(store),
  )..sender.accepts = false;
  await pumpEventQueue();
  return rig;
}

Future<void> _expectNothingPrivate(CrashReportsRig rig) async {
  final queue = (await rig.savedQueue())!;
  final report = rig.queue.unsent.single;
  final text = '$queue ${await savedAndSent(report)}';
  for (final private in [
    _secret,
    for (final time in [_crashedAt, _cutoff]) ...[
      '${time.millisecondsSinceEpoch}',
      '${time.millisecondsSinceEpoch ~/ 1000}',
      time.toIso8601String().split('T').first,
    ],
  ]) {
    expect(text, isNot(contains(private)));
  }
  final saved = jsonDecode(queue) as Map<String, Object?>;
  final savedReport = (saved['reports']! as List<Object?>).single;
  expect(_reportKeys, containsAll((savedReport! as Map<String, Object?>).keys));
}

void main() {
  test('#544 AC-27: an Android crash gives away no free text and no '
      'time', () async {
    FakeCrashChannel.start().answer = [
      {...androidCrash(_crashedAt, signal: 11), ..._secretFields},
    ];

    final rig = await _offlineRig(
      (store) => AndroidCrashSource(_builder('android'), store),
    );

    await _expectNothingPrivate(rig);
  });

  test('#544 AC-27: an iOS crash gives away no free text and no time, not '
      'even from its stack', () async {
    final channel = FakeCrashChannel.start();
    final rig = await _offlineRig((_) => IosCrashSource(_builder('ios')));

    await channel.send({
      ...iosCrash(
        _crashedAt,
        callStack: iosCallStack([
          {
            ...iosThread([
              {...iosFrame('Runner'), ..._secretFields},
              {...iosFrame('libsystem_c.dylib', uuid: _secret)},
            ]),
            ..._secretFields,
          },
        ]),
      ),
      ..._secretFields,
    });
    await pumpEventQueue();

    await _expectNothingPrivate(rig);
  });
}
