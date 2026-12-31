import 'package:scaredy_cat/ui/formatting/durations/format_duration.dart';

import 'movie_listing.dart';
import 'movie_page.dart';
import 'page_jump_scare.dart';

/// The facts the site gives about a film, in the app's JSON shape. The site's
/// descriptions are copyrighted, so they never appear here.
abstract final class MovieFacts {
  static Map<String, Object?> of(MovieListing listing, MoviePage page) => {
    'title': listing.title,
    'director': listing.director,
    'year': listing.year,
    if (page.runtime case final runtime?) 'runtime': formatDuration(runtime),
    'jumpScares': page.jumpScares.map(scare).toList(),
  };

  static Map<String, Object?> scare(PageJumpScare scare) => {
    'time': scare.time,
    'type': scare.isMajor ? 'major' : 'minor',
  };
}
