/// The 5×4 color matrix that saturates a color by [amount] (1 leaves it
/// unchanged), with the luminance weights of the CSS `saturate()` filter so
/// glass matches the mockups drawn in CSS.
List<double> saturationMatrix(double amount) {
  final rest = 1 - amount;
  return [
    0.213 + 0.787 * amount, 0.715 * rest, 0.072 * rest, 0, 0, //
    0.213 * rest, 0.715 + 0.285 * amount, 0.072 * rest, 0, 0, //
    0.213 * rest, 0.715 * rest, 0.072 + 0.928 * amount, 0, 0, //
    0, 0, 0, 1, 0,
  ];
}
