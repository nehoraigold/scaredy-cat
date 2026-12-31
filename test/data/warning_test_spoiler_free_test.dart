import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/warnings/jump_scare_notification.dart';
import 'package:scaredy_cat/data/warnings/warning_notification_ids.dart';

import '../fakes/sample_movies.dart';
import 'notification_rig.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final targetPlatform in [TargetPlatform.android, TargetPlatform.iOS]) {
    test('AC-27: on $targetPlatform the test sends the movie warning\'s own '
        'title, with no body and nothing about a movie or scare', () async {
      final rig = NotificationRig.start(targetPlatform);

      await rig.test.sendAt(DateTime.now().add(const Duration(seconds: 10)));

      final arguments = rig.platform
          .callsTo('zonedSchedule')
          .map((call) => call.arguments as Map<Object?, Object?>)
          .singleWhere((args) => args['id'] == WarningNotificationIds.testId);
      expect(arguments['title'], JumpScareNotification.title);
      expect(arguments['body'], isNull);
      final text = arguments.values.whereType<String>().join(' ');
      for (final movie in SampleMovies.two) {
        expect(text, isNot(contains(movie.title)));
        for (final scare in movie.jumpScares) {
          expect(text, isNot(contains(scare.description)));
        }
      }
    });
  }
}
