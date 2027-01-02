import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../golden_stage.dart';
import 'decoded_gif.dart';
import 'motion_case.dart';
import 'motion_recorder.dart';
import 'moving_box.dart';

final _temp = Directory.systemTemp.createTempSync('motion_case');
final _newFolder = Directory('${_temp.path}/new_folder');
final _gif = File('${_newFolder.path}/open.gif');
final _frameSheet = File('${_newFolder.path}/open_frames.png');

const _holdShown = Duration(milliseconds: 600);

Future<void> _holdOnly(MotionRecorder motion) => motion.hold(_holdShown);

void _testOnBoxStage(
  String description,
  Future<void> Function(WidgetTester tester) body,
) => testOnGoldenStage(description, surface: MovingBox.surface, body: body);

void _testFailure(
  String description, {
  required Matcher failure,
  String? gifFile,
  Future<void> Function(MotionRecorder motion) act = _holdOnly,
  int slowdown = 1,
}) => _testOnBoxStage(description, (tester) async {
  final folder = Directory('${_temp.path}/failed')..createSync();
  final earlier = File('${folder.path}/open.gif')..writeAsStringSync('earlier');

  // Not throwsA, which can't wait for a future that pumps the tester.
  final error = await recordMotion(
    tester,
    gifFile: gifFile ?? earlier.path,
    pumpState: pumpBox,
    act: act,
    slowdown: slowdown,
  ).then<Object?>((_) => null, onError: (Object error) => error);

  expect(error, failure);
  expect(folder.listSync().map((file) => file.path), [earlier.path]);
  expect(earlier.readAsStringSync(), 'earlier');
  folder.deleteSync(recursive: true);
});

Matcher _badArgument(String name) =>
    isArgumentError.having((error) => error.name, 'name', name);

// The tests run in order: some check the files that the one before wrote.
void main() {
  tearDownAll(() => _temp.deleteSync(recursive: true));

  testMotion(
    'AC-11: testMotion writes into a folder that does not exist yet',
    gifFile: _gif.path,
    surface: MovingBox.surface,
    pumpState: pumpBox,
    act: moveBoxBetweenHolds,
  );

  _testOnBoxStage('AC-11: the GIF and its frame sheet are both there', (
    tester,
  ) async {
    expect(
      _newFolder.listSync().map((file) => file.path),
      unorderedEquals([_gif.path, _frameSheet.path]),
    );
    expect(img.decodePng(_frameSheet.readAsBytesSync()), isNotNull);
  });

  _testOnBoxStage('AC-5, AC-10: the GIF loops over every frame at its size', (
    tester,
  ) async {
    final gif = await DecodedGif.of(tester, _gif.readAsBytesSync());

    expect(gif.loopsForever, isTrue);
    expect(gif.frames.map((frame) => frame.shown), [
      _holdShown,
      for (var step = 0; step < 20; step++) MotionRecorder.frameShown,
      const Duration(seconds: 1),
    ]);
    expect(gif.frames.first.image.width, MovingBox.surface.width);
    expect(gif.frames.first.image.height, MovingBox.surface.height);
    expect(MovingBox.positionIn(gif.frames.first.image), 0);
    expect(MovingBox.positionIn(gif.frames.last.image), MovingBox.distance);
  });

  _testOnBoxStage('AC-12: a second run replaces both files', (tester) async {
    final earlierSheet = _frameSheet.readAsBytesSync();

    await recordMotion(
      tester,
      gifFile: _gif.path,
      pumpState: pumpBox,
      act: _holdOnly,
    );

    final gif = await DecodedGif.of(tester, _gif.readAsBytesSync());
    expect(gif.frames, hasLength(1));
    expect(_frameSheet.readAsBytesSync(), isNot(earlierSheet));
  });

  _testFailure(
    'AC-15: an act that records nothing fails',
    act: (motion) async {},
    failure: _badArgument('frames'),
  );

  _testFailure(
    'AC-15: recording for no time fails',
    act: (motion) => motion.record(Duration.zero),
    failure: _badArgument('frames'),
  );

  _testFailure(
    'AC-16: a slowdown of 0 writes nothing',
    slowdown: 0,
    failure: _badArgument('slowdown'),
  );

  for (final name in ['a.png', 'a']) {
    _testFailure(
      'AC-18: "$name" is not a GIF',
      gifFile: '${_temp.path}/failed/$name',
      failure: _badArgument('gifFile'),
    );
  }

  _testFailure(
    'AC-19: an act that throws after recording fails with its own error',
    act: (motion) async {
      await _holdOnly(motion);
      throw StateError('the sheet never opened');
    },
    failure: isStateError.having(
      (error) => error.message,
      'message',
      'the sheet never opened',
    ),
  );
}
