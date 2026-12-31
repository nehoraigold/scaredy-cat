import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:scaredy_cat/data/movies/movie_list_decoder.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';

class BundledMovieReader implements MovieReader {
  BundledMovieReader({
    required this._bundle,
    required this._decoder,
    this._assetKey = defaultAssetKey,
  });

  static const defaultAssetKey = 'assets/movies.json';

  final AssetBundle _bundle;
  final MovieListDecoder _decoder;
  final String _assetKey;

  @override
  Future<List<Movie>> readAll() async => _decoder.decode(await _loadBytes());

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
