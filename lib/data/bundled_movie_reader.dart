import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:scaredy_cat/data/movie_api_v1.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movie_reader.dart';

class BundledMovieReader implements MovieReader {
  BundledMovieReader({required this._bundle, this._assetKey = defaultAssetKey});

  static const defaultAssetKey = 'assets/movies.json';

  final AssetBundle _bundle;
  final String _assetKey;

  @override
  Future<List<Movie>> readAll() async => MovieApiV1.decode(await _loadBytes());

  // Also catches FlutterError, because that is how a missing asset is
  // reported: an expected data problem here, not a programming bug.
  Future<Uint8List> _loadBytes() async {
    try {
      final data = await _bundle.load(_assetKey);
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } on FlutterError {
      throw const MovieDataFailure();
    } on Exception {
      throw const MovieDataFailure();
    }
  }
}
