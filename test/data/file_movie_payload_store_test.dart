import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/file_movie_payload_store.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store_failure.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';

StoredMoviePayload _payload(List<int> bytes) => StoredMoviePayload(
  bytes: Uint8List.fromList(bytes),
  apiVersion: 'v1',
  savedAt: DateTime.utc(2026, 12, 29, 21),
);

void main() {
  late Directory folder;
  late FileMoviePayloadStore store;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('movie_payload_store');
    addTearDown(() => folder.deleteSync(recursive: true));
    store = FileMoviePayloadStore(directory: () async => folder);
  });

  File savedFile() => File('${folder.path}/${FileMoviePayloadStore.fileName}');

  test('EC-5: a missing file reads as nothing saved', () async {
    expect(await store.read(), isNull);
  });

  test('a write reads back exactly and replaces the previous one', () async {
    await store.write(_payload([1, 2, 3]));
    await store.write(_payload([4, 5]));

    final read = await store.read();
    expect(read?.bytes, [4, 5]);
    expect(read?.apiVersion, 'v1');
    expect(read?.savedAt, DateTime.utc(2026, 12, 29, 21));
    expect(
      File('${savedFile().path}${FileMoviePayloadStore.pendingSuffix}')
          .existsSync(),
      isFalse,
    );
  });

  test(
    'EC-5: a crash before the rename leaves the old file readable',
    () async {
      await store.write(_payload([1, 2, 3]));
      // What a write interrupted before its rename leaves behind.
      File('${savedFile().path}${FileMoviePayloadStore.pendingSuffix}')
          .writeAsBytesSync([9, 9]);

      expect((await store.read())?.bytes, [1, 2, 3]);
    },
  );

  test('a missing folder is created on write', () async {
    final nested = Directory('${folder.path}/not/yet');
    final nestedStore = FileMoviePayloadStore(directory: () async => nested);

    await nestedStore.write(_payload([7]));

    expect((await nestedStore.read())?.bytes, [7]);
  });

  test('EC-2: a corrupt file throws only MoviePayloadReadFailure', () async {
    savedFile().writeAsBytesSync([1, 2, 3]);

    await expectLater(store.read(), throwsA(isA<MoviePayloadReadFailure>()));
  });

  test('a folder that cannot be found fails as the matching failure', () async {
    final broken = FileMoviePayloadStore(
      directory: () async => throw const FileSystemException('no folder'),
    );

    await expectLater(broken.read(), throwsA(isA<MoviePayloadReadFailure>()));
    await expectLater(
      broken.write(_payload([1])),
      throwsA(isA<MoviePayloadWriteFailure>()),
    );
  });

  test('a bug is not hidden as a storage failure', () async {
    final buggy = FileMoviePayloadStore(
      directory: () async => throw StateError('bug'),
    );

    await expectLater(buggy.read(), throwsStateError);
  });
}
