import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/diagnostics/android_crash_source.dart';
import 'package:scaredy_cat/data/diagnostics/native_crash_report_builder.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';

import '../fakes/fake_crash_channel.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/report_capture.dart';

final _noon = DateTime.utc(2027, 1, 1, 12);
final _one = _noon.add(const Duration(hours: 1));
final _two = _noon.add(const Duration(hours: 2));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late InMemoryPreferenceStore store;

  setUp(() => store = InMemoryPreferenceStore());

  AndroidCrashSource create() {
    final source = AndroidCrashSource(
      const NativeCrashReportBuilder(
        platform: 'android',
        build: BuildInfo.unknown,
      ),
      store,
    );
    addTearDown(source.dispose);
    return source;
  }

  /// The times of the crashes one launch hands over.
  Future<List<DateTime>> launch() async {
    final times = <DateTime>[];
    create().onCrash = (crash) => times.add(crash.notBefore);
    await pumpEventQueue();
    return times;
  }

  test('#544 AC-16: each crash is handed over once, whatever the order, and a '
      'later launch hands over only newer ones', () async {
    final channel = FakeCrashChannel.start()
      ..answer = [
        androidCrash(_noon, signal: 6),
        androidCrash(_one, signal: 11),
      ];
    expect(await launch(), unorderedEquals([_noon, _one]));
    expect(await launch(), isEmpty);

    channel.answer = [
      androidCrash(_two),
      androidCrash(_one, signal: 11),
      androidCrash(_noon, signal: 6),
    ];
    expect(await launch(), [_two]);
    expect(await launch(), isEmpty);
    expect(channel.calls, everyElement('start'));
  });

  test('#544 AC-17: the newest time is saved before any is handed '
      'over', () async {
    FakeCrashChannel.start().answer = [androidCrash(_one), androidCrash(_noon)];
    final savedByThen = <Future<int?>>[];
    create().onCrash = (_) =>
        savedByThen.add(store.readInt(AndroidCrashSource.lastSeenKey));
    await pumpEventQueue();

    expect(
      await Future.wait(savedByThen),
      List.filled(2, _one.millisecondsSinceEpoch),
    );
  });

  for (final (name, breakStore, repairStore) in [
    (
      'read',
      () => store.failingReads.add(AndroidCrashSource.lastSeenKey),
      () => store.failingReads.clear(),
    ),
    ('save', () => store.failWrites = true, () => store.failWrites = false),
  ]) {
    test('#544 AC-17: when the last time seen fails to $name, none is handed '
        'over until a launch where it works', () async {
      FakeCrashChannel.start().answer = [androidCrash(_noon)];
      final reported = captureReports();
      breakStore();
      expect(await launch(), isEmpty);

      repairStore();

      expect(await launch(), [_noon]);
      expect(reported, isEmpty);
    });
  }

  for (final answer in [
    null,
    <Object?>[],
    'text',
    42,
    {'time': 1},
  ]) {
    test('#544 AC-18: an answer of $answer hands over and reports '
        'nothing', () async {
      FakeCrashChannel.start().answer = answer;
      final reported = captureReports();

      expect(await launch(), isEmpty);
      expect(reported, isEmpty);
    });
  }

  test('#544 AC-18: a failing or missing channel hands over and reports '
      'nothing', () async {
    final reported = captureReports();
    expect(await launch(), isEmpty);

    FakeCrashChannel.start().failure = PlatformException(code: 'failed');
    expect(await launch(), isEmpty);

    expect(reported, isEmpty);
  });

  test('#544 AC-18: malformed entries are skipped, and the valid ones are '
      'handed over', () async {
    FakeCrashChannel.start().answer = [
      null,
      'text',
      <String, Object?>{},
      {...androidCrash(_two), 'time': 'late'},
      {...androidCrash(_two), 'signal': 'eleven'},
      {...androidCrash(_two), 'isCurrentBuild': null},
      androidCrash(_one),
    ];

    expect(await launch(), [_one]);
  });

  test('#544 AC-19: after disposing, a late answer hands over '
      'nothing', () async {
    final held = Completer<void>();
    FakeCrashChannel.start()
      ..answer = [androidCrash(_noon)]
      ..heldAnswer = held;
    final times = <DateTime>[];
    final source = create()..onCrash = (crash) => times.add(crash.notBefore);
    await pumpEventQueue();

    source.dispose();
    held.complete();
    await pumpEventQueue();

    expect(times, isEmpty);
  });
}
