import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/movies/movie_search.dart';

/// A [MovieSearch] that counts its notifications.
(MovieSearch, int Function()) _counted() {
  final search = MovieSearch();
  addTearDown(search.dispose);
  var count = 0;
  search.addListener(() => count++);
  return (search, () => count);
}

void main() {
  test('AC-1: a new search is closed with an empty query', () {
    final search = MovieSearch();
    addTearDown(search.dispose);

    expect(search.isOpen, isFalse);
    expect(search.query, '');
  });

  test('AC-2: open notifies once, and a second open does not', () {
    final (search, notifications) = _counted();

    search.open();
    expect(search.isOpen, isTrue);
    expect(notifications(), 1);

    search.open();
    expect(notifications(), 1);
  });

  test('AC-3: close clears the query and notifies once; closing an empty '
      'closed search does not notify', () {
    final (search, notifications) = _counted();
    search
      ..open()
      ..updateQuery('scr');
    final before = notifications();

    search.close();
    expect(search.isOpen, isFalse);
    expect(search.query, '');
    expect(notifications(), before + 1);

    search.close();
    expect(notifications(), before + 1);
  });

  test('AC-4: updateQuery sets the query and notifies; the same value does '
      'not notify', () {
    final (search, notifications) = _counted();
    search.open();

    search.updateQuery('x');
    expect(search.query, 'x');
    expect(notifications(), 2);

    search.updateQuery('x');
    expect(notifications(), 2);
  });

  test('AC-5: updateQuery while closed is ignored', () {
    final (search, notifications) = _counted();

    search.updateQuery('x');

    expect(search.query, '');
    expect(notifications(), 0);
  });

  test('AC-6: reopening after close starts with an empty query', () {
    final search = MovieSearch()
      ..open()
      ..updateQuery('alien');
    addTearDown(search.dispose);

    search
      ..close()
      ..open();

    expect(search.isOpen, isTrue);
    expect(search.query, '');
  });
}
