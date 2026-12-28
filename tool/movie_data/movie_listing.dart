/// One row of the site's full movie list.
class MovieListing {
  const MovieListing({
    required this.title,
    required this.director,
    required this.year,
    required this.url,
  });

  final String title;
  final String director;
  final String year;
  final Uri url;

  /// The page's name, such as `alien-1979`, which the owner's choices use.
  String get page => url.pathSegments.firstOrNull ?? '$url';

  @override
  String toString() => '$title ($year), $director';
}
