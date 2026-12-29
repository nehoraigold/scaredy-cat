import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:scaredy_cat/app/startup_inputs.dart';
import 'package:scaredy_cat/data/background_movie_list_decoder.dart';
import 'package:scaredy_cat/data/timer_playback_clock.dart';

import '../../tool/coverage/coverage_config.dart';

void main() {
  test('AC-7: fromPlatform gives the real platform, resources and defines', () {
    final inputs = StartupInputs.fromPlatform();
    final client = inputs.createHttpClient();
    addTearDown(client.close);
    final clock = inputs.createPlaybackClock();
    addTearDown(clock.dispose);

    expect(inputs.platform, defaultTargetPlatform);
    expect(inputs.isWeb, kIsWeb);
    expect(inputs.bundle, same(rootBundle));
    expect(client, isA<http.Client>());
    expect(inputs.decoder, isA<BackgroundMovieListDecoder>());
    expect(clock, isA<TimerPlaybackClock>());
    // Tests run with no --dart-define, so every define is blank.
    expect([
      inputs.backendUrl,
      inputs.version,
      inputs.commit,
      inputs.builtAt,
    ], everyElement(isEmpty));
  });

  test('AC-7: main() only runs the app the factory builds from the '
      'platform', () {
    final main = File('lib/main.dart').readAsStringSync();
    final body = main.substring(main.indexOf('{') + 1, main.lastIndexOf('}'));

    expect(body.trim().split('\n').map((line) => line.trim()), [
      'WidgetsFlutterBinding.ensureInitialized();',
      'await initializeDateFormatting();',
      'runApp(ScaredyCatAppFactory.create(StartupInputs.fromPlatform()));',
    ]);
  });

  test('AC-7: main.dart stays inside the coverage gate', () {
    expect(excludedFromCoverage, isNot(contains('main.dart')));
  });
}
