import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart';

import 'motion_frame.dart';

const _maxTiles = 12;
const _tilesPerRow = 6;

/// Up to 12 evenly spaced [frames] side by side at half size, as one PNG, for
/// readers that can't watch a GIF. The first and last are always included.
Uint8List encodeFrameSheet(List<MotionFrame> frames) {
  checkHasFrames(frames);
  final tiles = [for (final frame in _sample(frames)) _halfSize(frame.image)];
  final tile = tiles.first;
  final sheet = Image(
    width: tile.width * min(tiles.length, _tilesPerRow),
    height: tile.height * (tiles.length / _tilesPerRow).ceil(),
    numChannels: tile.numChannels,
  );
  for (final (index, image) in tiles.indexed) {
    compositeImage(
      sheet,
      image,
      dstX: index % _tilesPerRow * tile.width,
      dstY: index ~/ _tilesPerRow * tile.height,
    );
  }
  return encodePng(sheet);
}

List<MotionFrame> _sample(List<MotionFrame> frames) {
  if (frames.length <= _maxTiles) return frames;
  final spacing = (frames.length - 1) / (_maxTiles - 1);
  return [
    for (var tile = 0; tile < _maxTiles; tile++)
      frames[(tile * spacing).round()],
  ];
}

Image _halfSize(Image image) => copyResize(
  image,
  width: image.width ~/ 2,
  height: image.height ~/ 2,
  interpolation: Interpolation.average,
);
