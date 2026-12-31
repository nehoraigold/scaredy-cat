import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie_list_age.dart';

import 'movie_list_backend_rig.dart';

void main() {
  late MovieListBackendRig rig;

  setUp(() => rig = MovieListBackendRig()..entityTag = '"v1"');

  test('AC-6: a 304 counts as a good download, like a 200: the list shows, '
      'lastGoodAt is now and nothing is reported', () async {
    await rig.saveList(MovieListBackendRig.listA);
    rig
      ..status = 304
      ..clock.advance(MovieListAge.staleAfter);
    final controller = rig.launch();

    await controller.load();
    expect(await controller.refresh(), isTrue);

    expect(rig.sentEntityTags, ['"v1"', '"v1"']);
    expect(titlesOf(controller), ['Film A']);
    expect(controller.lastGoodDownloadAt, rig.clock.current);
    expect(rig.failures.reported, isEmpty);
  });

  test('E-15: a 200 with "v1", then a 304, keeps the list and reports no '
      'failure', () async {
    final controller = rig.launch();
    await controller.load();
    expect(titlesOf(controller), ['Film A']);

    rig
      ..status = 304
      ..payload = MovieListBackendRig.listB;
    expect(await controller.refresh(), isTrue);

    expect(rig.sentEntityTags, [null, '"v1"']);
    expect(titlesOf(controller), ['Film A']);
    expect(rig.store.payload?.entityTag, '"v1"');
    expect(rig.failures.reported, isEmpty);
  });
}
