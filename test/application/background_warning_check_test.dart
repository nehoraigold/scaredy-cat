import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/warnings/background_warning_check.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';

import '../fakes/fake_background_warning_permission.dart';

void main() {
  late FakeBackgroundWarningPermission permission;
  late BackgroundWarningCheck check;
  late int notifications;

  setUp(() {
    permission = FakeBackgroundWarningPermission(
      access: BackgroundWarningAccess.notRequested,
    );
    check = BackgroundWarningCheck(permission);
    notifications = 0;
    check.addListener(() => notifications++);
  });

  group('AC-22: BackgroundWarningCheck', () {
    test('access is null while the check runs, then its result', () async {
      permission.isPending = true;
      final checking = check.check();

      expect(check.access, isNull);

      permission.answer();
      await checking;

      expect(check.access, BackgroundWarningAccess.notRequested);
      expect(notifications, 1);
    });

    test('request updates access to its result', () async {
      await check.check();
      permission.accessAfterRequest = BackgroundWarningAccess.denied;
      await check.request();

      expect(check.access, BackgroundWarningAccess.denied);
    });

    test('a second tap during a request makes one call', () async {
      await check.check();
      permission.isPending = true;
      final first = check.request();
      final second = check.request();
      permission.answer();
      await Future.wait([first, second]);

      expect(permission.requests, 1);
      expect(check.access, BackgroundWarningAccess.allowed);
    });

    test('disposing mid-request causes no error and no notification', () async {
      await check.check();
      permission.isPending = true;
      final requesting = check.request();
      check.dispose();
      permission.answer();
      await requesting;

      expect(notifications, 1);
    });

    test('a request can be made again after one finishes', () async {
      await check.check();
      await check.request();
      await check.request();

      expect(permission.requests, 2);
    });
  });
}
