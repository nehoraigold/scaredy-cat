import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:scaredy_cat/application/movies/movie_refresh_notice.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_load_failure_message.dart';
import 'package:scaredy_cat/ui/formatting/movies/refresh_failure_notice_text.dart';

const _enUs = Locale('en', 'US');

MovieRefreshNotice _notice({
  required DateTime savedAt,
  DateTime? reportedAt,
  MovieLoadFailure failure = const MovieNetworkFailure(),
}) => MovieRefreshNotice(
  failure,
  savedAt: savedAt,
  reportedAt: reportedAt ?? DateTime(2026, 12, 29),
);

void main() {
  setUpAll(initializeDateFormatting);

  test('AC-36: a network failure saved on 12 Dec this year', () {
    final text = refreshFailureNoticeText(
      _notice(savedAt: DateTime(2026, 12, 12)),
      _enUs,
    );

    expect(
      text,
      "Can't reach the server. Showing movies last saved on Dec 12.",
    );
  });

  test('AC-37: a list saved last year shows the year', () {
    final text = refreshFailureNoticeText(
      _notice(
        savedAt: DateTime(2025, 12, 28),
        reportedAt: DateTime(2026, 1, 2),
      ),
      _enUs,
    );

    expect(text, endsWith('saved on Dec 28, 2025.'));
  });

  test('AC-37: a list saved on 1 Jan, reported on 31 Dec, has no year', () {
    final text = refreshFailureNoticeText(
      _notice(savedAt: DateTime(2026), reportedAt: DateTime(2026, 12, 31)),
      _enUs,
    );

    expect(text, endsWith('saved on Jan 1.'));
  });

  test('AC-38: German and French use their own day, month order and '
      'names', () {
    final saved = _notice(savedAt: DateTime(2026, 12, 12));

    expect(
      refreshFailureNoticeText(saved, const Locale('de', 'DE')),
      endsWith('saved on 12. Dez.'),
    );
    expect(
      refreshFailureNoticeText(saved, const Locale('fr', 'FR')),
      endsWith('saved on 12 déc.'),
    );
  });

  test('AC-38: an unknown locale falls back to English', () {
    final text = refreshFailureNoticeText(
      _notice(savedAt: DateTime(2026, 12, 12)),
      const Locale('xx'),
    );

    expect(text, endsWith('saved on Dec 12.'));
  });

  for (final failure in const <MovieLoadFailure>[
    MovieNetworkFailure(),
    MovieServerFailure(503),
    MovieDataFailure(),
  ]) {
    test('AC-39: ${failure.runtimeType} leads with its own title', () {
      final text = refreshFailureNoticeText(
        _notice(savedAt: DateTime(2026, 12, 12), failure: failure),
        _enUs,
      );

      final title = MovieLoadFailureMessage.of(failure).title;
      expect(text, '$title. Showing movies last saved on Dec 12.');
    });
  }
}
