import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../tool/movie_data/movie_site.dart';

Uri _page(String name) => Uri.https('wheresthejump.com', '/$name/');

void main() {
  late Directory cache;
  late List<Uri> requests;
  late List<Duration> waits;
  late DateTime now;

  setUp(() {
    cache = Directory.systemTemp.createTempSync('movie_site');
    requests = [];
    waits = [];
    now = DateTime(2026);
  });
  tearDown(() => cache.deleteSync(recursive: true));

  MovieSite site({
    int status = 200,
    Duration? cacheLifetime = MovieSite.defaultCacheLifetime,
  }) => MovieSite(
    client: MockClient((request) async {
      requests.add(request.url);
      return http.Response.bytes(utf8.encode('Balagueró'), status);
    }),
    cache: cache,
    wait: (delay) async => waits.add(delay),
    now: () => now,
    cacheLifetime: cacheLifetime,
  );

  test('AC-1: without a cache lifetime, a cached page never expires', () async {
    await site(cacheLifetime: null).read(_page('one'));
    now = now.add(const Duration(days: 1));
    await site(cacheLifetime: null).read(_page('one'));
    now = now.add(const Duration(days: 365));
    await site(cacheLifetime: null).read(_page('one'));

    expect(requests, [_page('one')]);
  });

  test('AC-2: the second download waits 20 s, a cache hit never', () async {
    await site().read(_page('one'));
    await site().read(_page('two'));
    await site().read(_page('one'));

    expect(requests, [_page('one'), _page('two')]);
    expect(waits, [MovieSite.crawlDelay]);
  });

  test('AC-4: ignores a page whose write was interrupted', () async {
    File('${cache.path}/one.html.tmp').writeAsStringSync('half a pa');

    expect(await site().read(_page('one')), 'Balagueró');
    expect(requests, [_page('one')]);
    expect(File('${cache.path}/one.html.tmp').existsSync(), isFalse);
  });

  test('waits out the rest of the crawl delay, across runs', () async {
    await site().read(_page('one'));
    expect(waits, isEmpty);

    now = now.add(const Duration(seconds: 5));
    await site().read(_page('two'));
    expect(waits, [const Duration(seconds: 15)]);

    now = now.add(MovieSite.crawlDelay);
    await site().read(_page('three'));
    expect(waits, hasLength(1));
  });

  test('downloads a cached page again after a day', () async {
    await site().read(_page('one'));
    now = now.add(const Duration(days: 1));
    await site().read(_page('one'));

    expect(requests, hasLength(2));
  });

  test('reads a page as UTF-8 and downloads it only once', () async {
    expect(await site().read(_page('one')), 'Balagueró');
    expect(await site().read(_page('one')), 'Balagueró');
    expect(requests, [_page('one')]);
  });

  test('reports an error status and caches nothing', () async {
    await expectLater(
      site(status: 503).read(_page('one')),
      throwsA(isA<HttpException>()),
    );
    expect(File('${cache.path}/one.html').existsSync(), isFalse);
  });

  test('refuses other hosts, plain HTTP and unsafe page names', () async {
    for (final url in [
      Uri.https('example.com', '/one/'),
      Uri.http('wheresthejump.com', '/one/'),
      Uri.https('wheresthejump.com'),
      Uri.https('wheresthejump.com', '/'),
      Uri.parse('https://wheresthejump.com/..%2F..%2Fevil/'),
      Uri.parse('https://wheresthejump.com//x/'),
    ]) {
      await expectLater(
        site().read(url),
        throwsFormatException,
        reason: '$url',
      );
    }
    expect(requests, isEmpty);
  });
}
