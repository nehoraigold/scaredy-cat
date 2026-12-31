/// The cat expressions the app shows, and the only home of the logo asset
/// names. Every one is the no-fur version, because every screen is dark; its
/// face is see-through, so it only sits on the background (why: #169).
enum LogoExpression {
  normal,
  peeking,
  frustrated,
  confused,
  happy;

  String get assetPath => 'assets/logo/scaredycat_$name.svg';
}
