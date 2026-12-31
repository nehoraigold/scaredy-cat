import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/bundled_movie_reader.dart';
import 'package:scaredy_cat/data/warnings/jump_scare_notification.dart';

import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/sample_movies.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AC-15: the title is generic and names no scare', () async {
    expect(JumpScareNotification.title, 'Jump scare coming up');
    final shown = [
      JumpScareNotification.title,
      JumpScareNotification.channelName,
      JumpScareNotification.channelDescription,
    ];
    final shipped = await BundledMovieReader(
      bundle: rootBundle,
      decoder: const InlineMovieListDecoder(),
    ).readAll();
    for (final movie in [...SampleMovies.two, ...shipped]) {
      for (final scare in movie.jumpScares) {
        for (final text in shown) {
          expect(text, isNot(contains(scare.description)));
          expect(text.toLowerCase(), isNot(contains(scare.type.name)));
        }
      }
    }
  });

  test('AC-16: the Android channel buzzes quietly', () {
    const android = JumpScareNotification.android;

    expect(android.channelId, 'jump_scare_warnings');
    expect(android.channelName, 'Jump scare warnings');
    expect(android.channelDescription, 'Quiet buzz at each jump scare');
    expect(android.playSound, isFalse);
    expect(android.enableVibration, isTrue);
    expect(android.enableLights, isFalse);
    expect(android.channelShowBadge, isFalse);
  });

  test('AC-16: iOS plays the silent sound and shows no badge', () {
    const darwin = JumpScareNotification.darwin;

    expect(darwin.presentSound, isTrue);
    expect(darwin.presentBadge, isFalse);
    expect(darwin.presentBanner, isFalse);
    expect(darwin.presentList, isFalse);
    expect(darwin.presentAlert, isFalse);
  });
}
