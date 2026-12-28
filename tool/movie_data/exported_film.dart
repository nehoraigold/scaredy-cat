import 'movie_listing.dart';

/// One exported film: its listing, its TMDB id and its seed entry.
typedef ExportedFilm = ({
  MovieListing listing,
  int tmdbId,
  Map<String, Object?> movie,
});
