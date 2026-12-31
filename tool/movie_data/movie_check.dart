import 'dart:convert';

import 'package:scaredy_cat/data/movies/movie_json_decoder.dart';
import 'package:scaredy_cat/ui/formatting/durations/format_duration.dart';

/// Checks a movie with the app's own decoder, so the tools and the app always
/// accept the same data.
abstract final class MovieCheck {
  /// Why the app can't use [movie], or an empty list when it can.
  static List<String> problems(Map<String, Object?> movie) {
    try {
      final decoded = MovieJsonDecoder.decodeList(
        jsonEncode({
          MovieJsonDecoder.listKey: [movie],
        }),
      ).single;
      final times = [for (final scare in decoded.jumpScares) scare.time];
      return [
        for (var i = 1; i < times.length; i++)
          if (times[i] < times[i - 1])
            '${formatDuration(times[i])}: earlier than the scare before it',
      ];
    } on FormatException catch (error) {
      return [error.message];
    }
  }
}
