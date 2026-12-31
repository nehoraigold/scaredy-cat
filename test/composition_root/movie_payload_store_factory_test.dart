import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/composition_root/movie_payload_store_factory.dart';
import 'package:scaredy_cat/data/movies/file_movie_payload_store.dart';
import 'package:scaredy_cat/data/movies/shared_preferences_movie_payload_store.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';

import '../fakes/use_shared_preferences_platform.dart';

void main() {
  test('web keeps the list in browser storage', () {
    useSharedPreferencesPlatform(InMemorySharedPreferencesAsync.empty());

    expect(
      MoviePayloadStoreFactory.create(isWeb: true),
      isA<SharedPreferencesMoviePayloadStore>(),
    );
  });

  test('every other platform keeps it in a file', () {
    expect(
      MoviePayloadStoreFactory.create(isWeb: false),
      isA<FileMoviePayloadStore>(),
    );
  });
}
