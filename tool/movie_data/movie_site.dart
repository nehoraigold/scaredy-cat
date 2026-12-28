import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'atomic_file.dart';
import 'page_name.dart';
import 'page_source.dart';

/// Downloads pages from wheresthejump.com at the pace its robots.txt asks for.
class MovieSite implements PageSource {
  MovieSite({
    required this._client,
    required this._cache,
    this._wait = _sleep,
    this._now = DateTime.now,
    this._cacheLifetime = defaultCacheLifetime,
  });

  final http.Client _client;
  final Directory _cache;
  final Future<void> Function(Duration) _wait;
  final DateTime Function() _now;

  /// Null keeps cached pages forever.
  final Duration? _cacheLifetime;

  static final movieList = Uri.https('wheresthejump.com', '/full-movie-list/');
  static const crawlDelay = Duration(seconds: 20);
  static const defaultCacheLifetime = Duration(days: 1);
  static final _pageName = RegExp(r'^[a-z0-9-]+$');

  /// The page at [url], from the cache while it's younger than the cache
  /// lifetime.
  @override
  Future<String> read(Uri url) async {
    _checkIsSitePage(url);
    final cached = File('${_cache.path}/${url.pageName}.html');
    if (_isFresh(cached)) return cached.readAsStringSync();
    final body = await _download(url);
    AtomicFile.write(cached, body, modified: _now());
    return body;
  }

  Future<String> _download(Uri url) async {
    await _waitForTurn();
    final response = await _client.get(url);
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('HTTP ${response.statusCode}', uri: url);
    }
    return utf8.decode(response.bodyBytes);
  }

  // The last download is recorded on disk, so separate runs keep the pace too.
  Future<void> _waitForTurn() async {
    final marker = File('${_cache.path}/.last_download');
    if (marker.existsSync()) {
      final remaining = crawlDelay - _age(marker);
      if (remaining > Duration.zero) await _wait(remaining);
    }
    AtomicFile.write(marker, '', modified: _now());
  }

  // Page links come from a downloaded page, so they aren't trusted. The page's
  // name becomes a file name, so it must not reach outside the cache folder.
  static void _checkIsSitePage(Uri url) {
    final isSitePage =
        url.isScheme('https') &&
        url.host == movieList.host &&
        url.pathSegments.isNotEmpty &&
        _pageName.hasMatch(url.pageName);
    if (!isSitePage) {
      throw FormatException('Not an HTTPS page on ${movieList.host}', '$url');
    }
  }

  bool _isFresh(File file) {
    if (!file.existsSync()) return false;
    final lifetime = _cacheLifetime;
    return lifetime == null || _age(file) < lifetime;
  }

  Duration _age(File file) => _now().difference(file.lastModifiedSync());

  static Future<void> _sleep(Duration delay) => Future.delayed(delay);
}
