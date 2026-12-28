import 'package:flutter_test/flutter_test.dart';

import '../../../tool/movie_data/movie_catalog.dart';
import '../../../tool/movie_data/movie_draft.dart';
import '../../../tool/movie_data/movie_listing.dart';
import '../../../tool/movie_data/movie_page.dart';
import '../../../tool/movie_data/page_jump_scare.dart';

Map<String, Object?> _scare(String description, {String time = '0:10:00'}) => {
  'time': time,
  'description': description,
  'type': 'minor',
  'sourceDescription': 'A cat jumps out.',
};

MovieDraft _draft(List<Map<String, Object?>> scares, {Object? id = 'tmdb-1'}) =>
    MovieDraft({
      'id': ?id,
      'title': 'Film',
      'year': '1999',
      'jumpScares': scares,
    });

void main() {
  test('AC-24: a new draft has the facts and still needs an id and '
      'descriptions', () {
    final draft = MovieDraft.of(
      MovieListing(
        title: 'Film',
        director: 'Jane Doe',
        year: '1999',
        url: Uri.https('wheresthejump.com', '/film/'),
      ),
      const MoviePage(
        runtime: Duration(minutes: 112),
        jumpScares: [
          PageJumpScare(
            time: '0:10:00',
            isMajor: true,
            sourceDescription: 'A cat jumps out.',
          ),
        ],
      ),
    );

    expect(draft.json.keys.first, 'id');
    expect(draft.json, {
      'id': '',
      'title': 'Film',
      'director': 'Jane Doe',
      'year': '1999',
      'runtime': '1:52:00',
      'jumpScares': [
        {..._scare(''), 'type': 'major'},
      ],
    });
    expect(draft.problems, ['0:10:00: write a description', contains('"id"')]);
  });

  test('AC-24: an empty id, or an old draft with none, is a problem', () {
    final scares = [_scare('Cat leaps from hiding')];

    expect(_draft(scares, id: '').problems, [contains('"id"')]);
    expect(_draft(scares, id: null).problems, [contains('"id"')]);
  });

  test('AC-25: a finished draft lands in the catalog with its id', () {
    final movie = _draft([_scare('Cat leaps from hiding')]).toMovie();
    final rendered = const MovieCatalog([]).add(movie).render();

    expect(MovieCatalog.parse(rendered).movies.single['id'], 'tmdb-1');
  });

  test('a finished draft becomes a movie without the site text', () {
    final draft = _draft([_scare('Cat leaps from hiding')]);

    expect(draft.problems, isEmpty);
    expect(draft.toMovie()['jumpScares'], [
      {
        'time': '0:10:00',
        'description': 'Cat leaps from hiding',
        'type': 'minor',
      },
    ]);
  });

  test("rejects the site's text, whatever its case and punctuation", () {
    expect(_draft([_scare('a cat jumps out')]).problems, [contains('copies')]);
  });

  test('rejects scares out of order and times the app cannot read', () {
    expect(_draft([_scare('One'), _scare('Two', time: '0:09:00')]).problems, [
      contains('0:09:00: earlier'),
    ]);
    expect(_draft([_scare('One', time: '9:00')]).problems, [
      contains('h:mm:ss'),
    ]);
  });
}
