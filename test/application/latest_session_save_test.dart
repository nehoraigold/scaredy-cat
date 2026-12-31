import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/latest_session_save.dart';

import '../fakes/fake_saved_session_store.dart';
import '../fakes/saved_session_builder.dart';

void main() {
  final a = buildSavedSession(movieId: 'a');
  final b = buildSavedSession(movieId: 'b');
  final c = buildSavedSession(movieId: 'c');

  late FakeSavedSessionStore store;
  late LatestSessionSave save;

  setUp(() {
    store = FakeSavedSessionStore()..holdsCalls = true;
    save = LatestSessionSave(store);
  });

  Future<void> release(int index) {
    store.release(index);
    return pumpEventQueue();
  }

  test('AC-20: only the newest request waits behind a held write', () async {
    save
      ..write(a)
      ..write(b)
      ..write(c);
    await pumpEventQueue();
    expect(store.calls, [a]);

    await release(0);
    await release(1);

    expect(store.calls, [a, c]);
    expect(store.saved, same(c));
  });

  test('AC-21: a removal requested during a write wins', () async {
    save
      ..write(a)
      ..remove();

    await release(0);
    await release(1);

    expect(store.calls, [a, null]);
    expect(store.saved, isNull);
  });

  test('AC-21: a write requested during a removal wins', () async {
    store.saved = a;
    save
      ..remove()
      ..write(b);

    await release(0);
    await release(1);

    expect(store.calls, [null, b]);
    expect(store.saved, same(b));
  });

  test('AC-24: a request waiting behind a failed write still runs', () async {
    save
      ..write(a)
      ..remove();

    store.fail(0);
    await pumpEventQueue();
    await release(1);

    expect(store.calls, [a, null]);
  });

  test('AC-24: a request waiting behind a failed removal still runs', () async {
    save
      ..remove()
      ..write(b);

    store.fail(0);
    await pumpEventQueue();
    await release(1);

    expect(store.saved, same(b));
  });

  test('a request after everything finished runs', () async {
    save.write(a);
    await release(0);

    save.write(b);
    await release(1);

    expect(store.calls, [a, b]);
  });
}
