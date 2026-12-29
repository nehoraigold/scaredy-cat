import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'package:scaredy_cat/app/movie_list_sources.dart';
import 'package:scaredy_cat/data/backend_uri.dart';
import 'package:scaredy_cat/data/bundled_movie_reader.dart';
import 'package:scaredy_cat/data/http_movie_reader.dart';
import 'package:scaredy_cat/data/movie_list_decoder.dart';
import 'package:scaredy_cat/data/no_saved_movie_list.dart';
import 'package:scaredy_cat/data/saving_movie_list_decoder.dart';
import 'package:scaredy_cat/data/stored_movie_list_reader.dart';
import 'package:scaredy_cat/domain/movie_payload_store.dart';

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
    if (backendUrl.trim().isEmpty) {
      return MovieListSources(
        reader: BundledMovieReader(bundle: bundle, decoder: decoder),
        saved: const NoSavedMovieList(),
        refreshesOnReopen: false,
      );
    }
    final baseUri = BackendUri.parse(backendUrl);
    final store = createStore();
    return MovieListSources(
      reader: HttpMovieReader(
        client: createHttpClient(),
        decoder: SavingMovieListDecoder(inner: decoder, store: store, now: now),
        baseUri: baseUri,
      ),
      saved: StoredMovieListReader(store: store, decoder: decoder),
      refreshesOnReopen: true,
    );
  }
}
