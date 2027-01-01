import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/diagnostics/ios_crash_source.dart';
import 'package:scaredy_cat/data/diagnostics/native_crash_report_builder.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';

import '../fakes/fake_crash_channel.dart';
import '../fakes/report_capture.dart';

final _noon = DateTime.utc(2027, 1, 1, 12);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<String> handedOver;

  setUp(() => handedOver = []);

  IosCrashSource listen() {
    final source = IosCrashSource(
      const NativeCrashReportBuilder(platform: 'ios', build: BuildInfo.unknown),
    )..onCrash = (crash) => handedOver.add(crash.report.name);
    addTearDown(source.dispose);
    return source;
  }

  test('#544 AC-20: a crash sent before start is answered is handed over, and '
      'later ones too', () async {
    final held = Completer<void>();
    final channel = FakeCrashChannel.start()..heldAnswer = held;
    listen();
    await pumpEventQueue();
    expect(channel.calls, ['start']);

    await channel.send(iosCrash(_noon));
    expect(handedOver, ['signal 11']);

    held.complete();
    await pumpEventQueue();
    await channel.send(iosCrash(_noon, signal: 6));
    expect(handedOver, ['signal 11', 'signal 6']);
  });

  test('#544 AC-21: a failing or missing channel hands over and reports '
      'nothing', () async {
    final reported = captureReports();
    listen();
    await pumpEventQueue();

    FakeCrashChannel.start().failure = PlatformException(code: 'failed');
    listen();
    await pumpEventQueue();

    expect(handedOver, isEmpty);
    expect(reported, isEmpty);
  });

  test('#544 AC-21: malformed and unknown calls are ignored', () async {
    final reported = captureReports();
    final channel = FakeCrashChannel.start();
    listen();

    await channel.send(null);
    await channel.send('text');
    await channel.send({...iosCrash(_noon), 'time': 'late'});
    await channel.send(iosCrash(_noon), method: 'somethingElse');

    expect(handedOver, isEmpty);
    expect(reported, isEmpty);
  });

  test('#544 AC-21: after disposing, a crash is not handed over', () async {
    final channel = FakeCrashChannel.start();
    listen().dispose();

    await channel.send(iosCrash(_noon));

    expect(handedOver, isEmpty);
  });
}
