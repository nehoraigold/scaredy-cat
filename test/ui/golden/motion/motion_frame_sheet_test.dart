import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart';

import '../golden_surface.dart';
import 'motion_frame.dart';
import 'motion_frame_sheet.dart';
import 'motion_recorder.dart';

const _tileWidth = 180;
const _tileHeight = 320;

/// [count] frames, each one shade of red, so a tile tells which frame it is.
List<MotionFrame> _frames(int count) => [
  for (var index = 0; index < count; index++)
    MotionFrame(_plain(index), shown: MotionRecorder.frameShown),
];

Image _plain(int index) {
  final image = Image(
    width: goldenSurface.width.toInt(),
    height: goldenSurface.height.toInt(),
    numChannels: 4,
  );
  return fill(image, color: ColorRgba8(index * 10, 0, 0, 255));
}

Image _sheetOf(int count) => decodePng(encodeFrameSheet(_frames(count)))!;

/// The frame that each of [count] tiles shows, in reading order.
List<int> _tiles(Image sheet, int count) => [
  for (var tile = 0; tile < count; tile++)
    sheet
            .getPixel(
              tile % 6 * _tileWidth + _tileWidth ~/ 2,
              tile ~/ 6 * _tileHeight + _tileHeight ~/ 2,
            )
            .r ~/
        10,
];

void main() {
  test('AC-13: 22 frames become 12 evenly spaced half-size tiles', () {
    final sheet = _sheetOf(22);

    expect((sheet.width, sheet.height), (6 * _tileWidth, 2 * _tileHeight));
    expect(_tiles(sheet, 12), [0, 2, 4, 6, 8, 10, 11, 13, 15, 17, 19, 21]);
  });

  for (final (count, columns, rows, tiles) in [
    (1, 1, 1, [0]),
    (5, 5, 1, [0, 1, 2, 3, 4]),
    (12, 6, 2, [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]),
    (13, 6, 2, [0, 1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 12]),
  ]) {
    test('AC-14: $count frames become ${tiles.length} tiles', () {
      final sheet = _sheetOf(count);

      expect(
        (sheet.width, sheet.height),
        (columns * _tileWidth, rows * _tileHeight),
      );
      expect(_tiles(sheet, tiles.length), tiles);
    });
  }

  test('AC-15: no frames make no sheet', () {
    expect(() => encodeFrameSheet([]), throwsArgumentError);
  });
}
