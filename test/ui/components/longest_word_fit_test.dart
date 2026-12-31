import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/text/longest_word_fit.dart';

const _fontSize = 32.0;
const _fit = LongestWordFit(
  style: TextStyle(fontSize: _fontSize),
  textDirection: TextDirection.ltr,
);
const _double = TextScaler.linear(2);

double _wordWidth(String word, TextScaler scaler) {
  final painter = TextPainter(
    text: TextSpan(text: word, style: _fit.style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

void main() {
  testWidgets('returns the user scaler when the longest word fits', (
    tester,
  ) async {
    expect(_fit.scalerFor('The Cat', _double, 1000), same(_double));
  });

  testWidgets('returns the user scaler for an unbounded width', (tester) async {
    expect(
      _fit.scalerFor('The Haunting', _double, double.infinity),
      same(_double),
    );
  });

  testWidgets('shrinks until the longest word fits the width', (tester) async {
    final scaler = _fit.scalerFor('The Haunting', _double, 120);

    expect(scaler.scale(_fontSize), lessThan(_double.scale(_fontSize)));
    expect(_wordWidth('Haunting', scaler), lessThanOrEqualTo(120));
  });

  testWidgets('starts from the size a nonlinear user scaler gives', (
    tester,
  ) async {
    const capped = _CappedScaler(maxSize: 40);
    final scaler = _fit.scalerFor('Haunting', capped, 120);

    expect(scaler.scale(_fontSize), lessThan(40));
    expect(_wordWidth('Haunting', scaler), lessThanOrEqualTo(120));
  });
}

/// Doubles sizes but never past [maxSize], like a system scaler that grows
/// large text less than small text.
final class _CappedScaler extends TextScaler {
  const _CappedScaler({required this.maxSize});

  final double maxSize;

  @override
  double scale(double fontSize) => (fontSize * 2).clamp(0, maxSize).toDouble();

  @override
  double get textScaleFactor => 2;

  @override
  TextScaler clamp({double minScaleFactor = 0, double? maxScaleFactor}) => this;
}
