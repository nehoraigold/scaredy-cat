import 'package:scaredy_cat/domain/playback/skip_amount.dart';

/// Which way a skip arrow moves the timer.
enum SkipDirection {
  back(-1),
  forward(1);

  const SkipDirection(this._sign);

  final int _sign;

  /// [amount] as a move of the timer: negative for [back].
  Duration offsetOf(SkipAmount amount) => amount.duration * _sign;
}
