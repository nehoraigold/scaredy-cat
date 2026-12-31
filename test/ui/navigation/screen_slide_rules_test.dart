import 'dart:io';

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

  test('AC-37: docs/ARCHITECTURE.md has the #229 rules', () {
    final doc = File('docs/ARCHITECTURE.md').readAsStringSync();

    expect(
      doc,
      contains(
        'Screens are pushed only as ScreenSlideRoute, never '
        'MaterialPageRoute: it owns the push transition, its reduce-motion '
        'durations and the iOS edge swipe (EdgeSwipeBack), and a screen that '
        'hands over to the one below pops with ScreenSlideRoute.popInPlace '
        '(why: #229).',
      ),
    );
    expect(
      doc,
      contains(
        'Content that fades and rises in uses FadeRiseTransition, and a state '
        'swap that only fades uses FadeSwitcher; a leaving child only fades, '
        'takes no taps and leaves semantics at once (why: #227, #229).',
      ),
    );
  });
}

// A subtype check on the types alone, since their constructors are private.
bool _extendsScreenSlideRoute<T extends Route<void>>() =>
    <T>[] is List<ScreenSlideRoute<void>>;
