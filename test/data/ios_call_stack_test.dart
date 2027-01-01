import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/diagnostics/ios_call_stack.dart';

import '../fakes/ios_call_stacks.dart';

void main() {
  test('#544 AC-25: frames come from the crashed thread, root first', () {
    final stack = iosCallStack([
      iosThread([iosFrame('Idle')], isCrashed: false),
      iosThread([
        iosFrame('Flutter', uuid: 'F1', offset: 1),
        iosFrame('App', uuid: 'A1', offset: 2),
        iosFrame('Runner', uuid: 'R1', offset: 3),
      ]),
    ]);

    expect(IosCallStack.framesOf(stack), [
      'Flutter (F1:1)',
      'App (A1:2)',
      'Runner (R1:3)',
    ]);
  });

  test('#544 AC-25: of several subframes the first is followed', () {
    final stack = iosCallStack([
      {
        'threadAttributed': true,
        'callStackRootFrames': [
          {
            ...iosFrame('libone.dylib'),
            'subFrames': [iosFrame('libtwo.dylib'), iosFrame('libthree.dylib')],
          },
          iosFrame('libfour.dylib'),
        ],
      },
    ]);

    expect(IosCallStack.framesOf(stack), ['libone.dylib', 'libtwo.dylib']);
  });

  test('#544 AC-25: a system binary gives only its name', () {
    final stack = iosCallStack([
      iosThread([iosFrame('libsystem_kernel.dylib', uuid: 'SECRET')]),
    ]);

    expect(IosCallStack.framesOf(stack), ['libsystem_kernel.dylib']);
  });

  test('#544 AC-25: at most 20 frames are kept, the first ones', () {
    final stack = iosCallStack([
      iosThread([for (var i = 0; i < 50; i++) iosFrame('lib$i')]),
    ]);

    expect(IosCallStack.framesOf(stack), [
      for (var i = 0; i < 20; i++) 'lib$i',
    ]);
  });

  final crashedThread = iosThread([iosFrame('Runner')]);
  for (final (name, stack) in <(String, Object?)>[
    ('missing', null),
    ('not text', 42),
    ('not JSON', '{"callStacks": oops'),
    ('a list', '[]'),
    ('no threads', '{}'),
    ('threads of the wrong shape', '{"callStacks": {"a": 1}}'),
    ('not threads', iosCallStack([1, 'text', null])),
    (
      'no crashed thread',
      iosCallStack([
        iosThread([iosFrame('Runner')], isCrashed: false),
      ]),
    ),
    (
      'root frames of the wrong shape',
      iosCallStack([
        {...crashedThread, 'callStackRootFrames': 'text'},
      ]),
    ),
  ]) {
    test('#544 AC-26: a stack that is $name gives no frames', () {
      expect(IosCallStack.framesOf(stack), isEmpty);
    });
  }

  test('#544 AC-26: a frame with no name is left out, and one of ours with no '
      'location gives its name', () {
    final stack = jsonEncode({
      'callStacks': [
        iosThread([
          {'binaryUUID': 'SECRET', 'address': 7},
          {'binaryName': 'Runner', 'binaryUUID': 5},
          {'binaryName': 7},
          iosFrame('App', uuid: 'A1', offset: 2),
        ]),
      ],
    });

    expect(IosCallStack.framesOf(stack), ['Runner', 'App (A1:2)']);
  });

  test('#544 AC-26: a long frame is cut to 200 characters', () {
    final stack = iosCallStack([
      iosThread([iosFrame('l' * 500), iosFrame('Runner', uuid: 'A' * 500)]),
    ]);

    final frames = IosCallStack.framesOf(stack);

    expect(frames, hasLength(2));
    expect(frames.map((frame) => frame.length), everyElement(200));
  });
}
