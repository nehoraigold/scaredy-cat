import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_message.dart';

import '../../fakes/sample_movies.dart';

void main() {
  test('AC-29: each shown state has its copy, the others have none', () {
    for (final access in [
      BackgroundWarningAccess.unsupported,
      BackgroundWarningAccess.allowed,
    ]) {
      expect(NotificationStatusMessage.of(access), isNull, reason: access.name);
    }
    expect(
      NotificationStatusMessage.of(BackgroundWarningAccess.notRequested),
      NotificationStatusMessage.notRequested,
    );
    expect(
      NotificationStatusMessage.of(BackgroundWarningAccess.denied),
      NotificationStatusMessage.denied,
    );
  });

  test('AC-29: only denied is a warning', () {
    expect(NotificationStatusMessage.notRequested.isWarning, isFalse);
    expect(NotificationStatusMessage.denied.isWarning, isTrue);
  });

  test('AC-29: no card copy names a scare', () {
    final copy = [
      NotificationStatusMessage.turnOnLabel,
      NotificationStatusMessage.notRequested.text,
      NotificationStatusMessage.denied.text,
    ];
    for (final movie in SampleMovies.two) {
      for (final scare in movie.jumpScares) {
        for (final text in copy) {
          expect(text, isNot(contains(scare.description)));
        }
      }
    }
  });
}
