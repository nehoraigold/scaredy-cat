import 'package:scaredy_cat/domain/playback/playback_range.dart';

/// Where the viewer has dragged playback to around the progress ring.
final class PlaybackDrag {
  PlaybackDrag.from(Duration start, {required PlaybackRange range})
    : this._(
        _wholeSeconds(range.clamp(start)),
        range,
        turns: 0,
        hasMoved: false,
      );

  const PlaybackDrag._(
    this._start,
    this._range, {
    required this._turns,
    required this.hasMoved,
  });

  final Duration _start;
  final PlaybackRange _range;

  /// Every turn so far, even past a stop, so a drag that went past one has to
  /// come all the way back before [position] moves again.
  final double _turns;

  /// Stays true once [position] has changed, even if it's dragged back.
  final bool hasMoved;

  /// In whole seconds, except at the range's end, which it reaches exactly.
  Duration get position => hasMoved ? _positionAfter(_turns) : _start;

  bool get isAtStop => position == Duration.zero || position == _range.end;

  /// Follows the clock to [position] until the first move, so a long still
  /// hold loses no time.
  PlaybackDrag startingAt(Duration position) => hasMoved
      ? this
      : PlaybackDrag._(
          _wholeSeconds(_range.clamp(position)),
          _range,
          turns: _turns,
          hasMoved: false,
        );

  /// Turns the ring by [turns]: 1 is the whole ring, negative is back.
  PlaybackDrag turnedBy(double turns) {
    final total = _turns + turns;
    return PlaybackDrag._(
      _start,
      _range,
      turns: total,
      hasMoved: hasMoved || _positionAfter(total) != _start,
    );
  }

  Duration _positionAfter(double turns) =>
      _range.shift(_start, _wholeSeconds(_range.end * turns));

  static Duration _wholeSeconds(Duration time) =>
      Duration(seconds: time.inSeconds);
}
