import 'dart:ui';

import 'package:intl/intl.dart';
import 'package:scaredy_cat/application/movies/movie_refresh_notice.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_load_failure_message.dart';

/// The words of a refresh failure notice: the failure's title, then when the
/// list on screen was saved, as day and short month in [locale], with the
/// year only when it isn't the year the refresh failed. A locale the date
/// data doesn't know falls back to English.
String refreshFailureNoticeText(MovieRefreshNotice notice, Locale locale) {
  final title = MovieLoadFailureMessage.of(notice.failure).title;
  final savedAt = notice.savedAt.toLocal();
  final isSameYear = savedAt.year == notice.reportedAt.toLocal().year;
  final date = _dateFormat(locale, withYear: !isSameYear).format(savedAt);
  // Some locales end a short month with a period, which also ends the
  // sentence.
  final stop = date.endsWith('.') ? '' : '.';
  return '$title. Showing movies last saved on $date$stop';
}

DateFormat _dateFormat(Locale locale, {required bool withYear}) {
  final name = Intl.verifiedLocale(
    locale.toLanguageTag().replaceAll('-', '_'),
    DateFormat.localeExists,
    onFailure: (_) => _fallbackLocale,
  );
  return withYear ? DateFormat.yMMMd(name) : DateFormat.MMMd(name);
}

const _fallbackLocale = 'en';
