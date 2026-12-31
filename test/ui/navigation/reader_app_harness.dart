import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';

import '../../fakes/app_builder.dart';

/// Pumps the whole app over any [reader], such as one that never answers,
/// and pumps one frame so its first load starts.
Future<void> pumpAppReading(WidgetTester tester, MovieReader reader) async {
  await tester.pumpWidget(buildApp(reader));
  await tester.pump();
}
