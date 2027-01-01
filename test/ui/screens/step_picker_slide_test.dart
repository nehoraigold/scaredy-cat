import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/playback/skip_amount.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/step_picker_slide.dart';

const _onFifteen = Offset(0, 15);
const _onThirty = Offset(0, 30);
const _nowhere = Offset.zero;

/// A slide over a picker with two options, and what it reported.
class _Slide {
  int lookups = 0;
  final marks = <SkipAmount?>[];
  final picks = <SkipAmount>[];

  late final slide = StepPickerSlide(
    amountAt: _amountAt,
    onMarked: _onMarked,
    onPicked: picks.add,
  );

  void _onMarked() => marks.add(slide.marked);

  SkipAmount? _amountAt(Offset place) {
    lookups++;
    return switch (place) {
      _onFifteen => SkipAmount.fifteenSeconds,
      _onThirty => SkipAmount.thirtySeconds,
      _ => null,
    };
  }
}

void main() {
  late _Slide it;
  setUp(() => it = _Slide());

  test('#526 AC-32: reports each change of mark once', () {
    for (final place in [
      _nowhere,
      _onFifteen,
      _onFifteen,
      _onThirty,
      _nowhere,
    ]) {
      it.slide.moveTo(place);
    }

    expect(it.marks, [
      SkipAmount.fifteenSeconds,
      SkipAmount.thirtySeconds,
      null,
    ]);
    expect(it.picks, isEmpty);
  });

  test('#526 AC-32: releasing picks the marked amount once, without looking '
      'again', () {
    it.slide.moveTo(_onFifteen);

    it.slide.release();
    it.slide.release();

    expect(it.picks, [SkipAmount.fifteenSeconds]);
    expect(it.lookups, 1);
  });

  test('#526 AC-32: releasing with nothing marked picks nothing', () {
    it.slide.moveTo(_onFifteen);
    it.slide.moveTo(_nowhere);

    it.slide.release();

    expect(it.picks, isEmpty);
  });

  test('#526 AC-32: cancelling unmarks and picks nothing', () {
    it.slide.moveTo(_onFifteen);

    it.slide.cancel();
    it.slide.release();

    expect(it.marks, [SkipAmount.fifteenSeconds, null]);
    expect(it.picks, isEmpty);
  });

  test('#526 AC-32: after the picker closed, nothing is marked or picked', () {
    it.slide.moveTo(_onFifteen);
    it.slide.end();

    it.slide.moveTo(_onThirty);
    it.slide.release();
    it.slide.cancel();

    expect(it.marks, [SkipAmount.fifteenSeconds]);
    expect(it.picks, isEmpty);
  });

  for (final (name, finish) in <(String, void Function(StepPickerSlide))>[
    ('lifts', (slide) => slide.release()),
    ('is cancelled', (slide) => slide.cancel()),
    ('loses its picker', (slide) => slide.end()),
  ]) {
    test('has ended once the finger $name', () {
      it.slide.moveTo(_onFifteen);
      expect(it.slide.hasEnded, isFalse);

      finish(it.slide);

      expect(it.slide.hasEnded, isTrue);
    });
  }
}
