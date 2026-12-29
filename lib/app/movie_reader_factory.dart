import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'package:scaredy_cat/data/backend_uri.dart';
import 'package:scaredy_cat/data/bundled_movie_reader.dart';
import 'package:scaredy_cat/data/http_movie_reader.dart';
import 'package:scaredy_cat/data/movie_list_decoder.dart';
import 'package:scaredy_cat/domain/movie_reader.dart';

abstract final class MovieReaderFactory {
  /// A blank [backendUrl] means no backend is configured, so the bundled data
  /// is used. A set but invalid URL still fails fast, so a typo can't quietly
  /// ship stale bundled data.
  static MovieReader create({
    required String backendUrl,
    required AssetBundle bundle,
    required http.Client Function() createHttpClient,
    required MovieListDecoder decoder,
  }) {
    if (backendUrl.trim().isEmpty) {
      return BundledMovieReader(bundle: bundle, decoder: decoder);
    }
    final baseUri = BackendUri.parse(backendUrl);
    return HttpMovieReader(
      client: createHttpClient(),
      decoder: decoder,
      baseUri: baseUri,
    );
  }
}
