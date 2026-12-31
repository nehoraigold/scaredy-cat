import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/composition_root/background_warnings_factory.dart';
import 'package:scaredy_cat/data/warnings/local_notification_background_warnings.dart';
import 'package:scaredy_cat/data/warnings/local_notification_warning_test.dart';
import 'package:scaredy_cat/data/warnings/no_background_warnings.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';

void main() {
  group('AC-20: BackgroundWarningsFactory', () {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      test('$platform phones get notifications', () {
        final ports = BackgroundWarningsFactory.create(
          platform: platform,
          isWeb: false,
        );

        expect(ports.permission, isA<LocalNotificationBackgroundWarnings>());
        expect(ports.scheduler, same(ports.permission));
      });
    }

    for (final platform in TargetPlatform.values) {
      test('$platform on the web gets none', () {
        final ports = BackgroundWarningsFactory.create(
          platform: platform,
          isWeb: true,
        );

        expect(ports.permission, isA<NoBackgroundWarnings>());
        expect(ports.scheduler, isA<NoBackgroundWarnings>());
      });
    }

    for (final platform in [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.fuchsia,
    ]) {
      test('$platform gets none', () {
        final ports = BackgroundWarningsFactory.create(
          platform: platform,
          isWeb: false,
        );

        expect(ports.permission, isA<NoBackgroundWarnings>());
      });
    }
  });

  group('#355: BackgroundWarningsFactory', () {
    test('phones send the test as a local notification', () {
      final ports = BackgroundWarningsFactory.create(
        platform: TargetPlatform.android,
        isWeb: false,
      );

      expect(ports.testSender, isA<LocalNotificationWarningTest>());
    });

    test('platforms with no notifications get no test', () {
      final ports = BackgroundWarningsFactory.create(
        platform: TargetPlatform.iOS,
        isWeb: true,
      );

      expect(ports.testSender, isA<NoBackgroundWarnings>());
    });

    for (final (platform, isWeb, expected) in [
      (TargetPlatform.iOS, true, WarningDestination.none),
      (TargetPlatform.android, true, WarningDestination.none),
      (TargetPlatform.android, false, WarningDestination.phone),
      (TargetPlatform.iOS, false, WarningDestination.phoneOrWatch),
      (TargetPlatform.macOS, false, WarningDestination.none),
      (TargetPlatform.windows, false, WarningDestination.none),
      (TargetPlatform.linux, false, WarningDestination.none),
    ]) {
      test('AC-11: $platform${isWeb ? ' on the web' : ''} → $expected', () {
        final ports = BackgroundWarningsFactory.create(
          platform: platform,
          isWeb: isWeb,
        );

        expect(ports.destination, expected);
      });
    }
  });

  test('AC-20: NoBackgroundWarnings is unsupported and does nothing', () async {
    const none = NoBackgroundWarnings();

    expect(await none.check(), BackgroundWarningAccess.unsupported);
    expect(await none.request(), BackgroundWarningAccess.unsupported);
    expect(none.cancelAll, returnsNormally);
  });

  test('#419 AC-16: NoBackgroundWarnings leaves nothing pending', () async {
    const none = NoBackgroundWarnings();

    expect(await none.scheduleAt([DateTime.now()]), isEmpty);
  });
}
