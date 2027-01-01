import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/routes/movie_route.dart';
import 'package:scaredy_cat/ui/navigation/routes/ready_route.dart';
import 'package:scaredy_cat/ui/navigation/routes/screen_slide_route.dart';

import '../../architecture/source_file.dart';

void main() {
  test('AC-36: lib/ never uses MaterialPageRoute', () {
    final users = SourceFile.allUnder('lib')
        .where((file) => file.source.contains('MaterialPageRoute'))
        .map((file) => file.libPath);

    expect(users, isEmpty);
  });

  test('AC-36: MovieRoute and ReadyRoute are ScreenSlideRoutes', () {
    expect(_extendsScreenSlideRoute<MovieRoute>(), isTrue);
    expect(_extendsScreenSlideRoute<ReadyRoute>(), isTrue);
  });
}

// A subtype check on the types alone, since their constructors are private.
bool _extendsScreenSlideRoute<T extends Route<void>>() =>
    <T>[] is List<ScreenSlideRoute<void>>;
