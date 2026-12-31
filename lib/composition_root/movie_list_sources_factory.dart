import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'package:scaredy_cat/composition_root/movie_list_sources.dart';
import 'package:scaredy_cat/data/movies/backend_uri.dart';
import 'package:scaredy_cat/data/movies/bundled_movie_reader.dart';
import 'package:scaredy_cat/data/movies/current_movie_payload.dart';
import 'package:scaredy_cat/data/movies/http_movie_reader.dart';
import 'package:scaredy_cat/data/movies/movie_list_decoder.dart';
import 'package:scaredy_cat/data/movies/no_saved_movie_list.dart';
import 'package:scaredy_cat/data/movies/stored_movie_download_cache.dart';
import 'package:scaredy_cat/data/movies/stored_movie_list_reader.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store.dart';

abstract final class MovieListSourcesFactory {
  /// A blank [backendUrl] means no backend is configured, so the bundled data
  /// is used and nothing is saved. A set but invalid URL still fails fast, so
  /// a typo can't quietly ship stale bundled data. [createStore] is called
  /// only for a backend, so bundled builds never touch storage.
  static MovieListSources create({
    required String backendUrl,
    required AssetBundle bundle,
    required http.Client Function() createHttpClient,
    required MovieListDecoder decoder,
    required MoviePayloadStore Function() createStore,
    required DateTime Function() now,
  }) {
    if (BackendUri.isUnset(backendUrl)) {
      return MovieListSources(
        reader: BundledMovieReader(bundle: bundle, decoder: decoder),
        saved: const NoSavedMovieList(),
        canRefresh: false,
      );
    }
    final baseUri = BackendUri.parse(backendUrl);
    final store = createStore();
    final current = CurrentMoviePayload(store: store);
    return MovieListSources(
      reader: HttpMovieReader(
        client: createHttpClient(),
        cache: StoredMovieDownloadCache(
          current: current,
          store: store,
          decoder: decoder,
          now: now,
        ),
        baseUri: baseUri,
      ),
      saved: StoredMovieListReader(current: current, decoder: decoder),
      canRefresh: true,
    );
  }
}
