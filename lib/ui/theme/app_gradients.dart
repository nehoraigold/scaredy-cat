import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_palette.dart';
import 'package:scaredy_cat/ui/theme/ellipse_gradient_transform.dart';

/// A look's gradients, built only from its [AppPalette], and the masks, which
/// are the same in every look.
final class AppGradients {
  AppGradients(this._palette);

  final AppPalette _palette;

  /// A violet light that fades to near-black: an ellipse 120% of the width
  /// by 46% of the height, centered at the top.
  late final Gradient background = RadialGradient(
    center: Alignment.topCenter,
    radius: 1,
    colors: [
      _palette.backgroundGlow,
      _palette.backgroundMid,
      _palette.background,
    ],
    stops: const [0, 0.55, 1],
    transform: const EllipseGradientTransform(Alignment.topCenter, 1.2, 0.46),
  );

  /// Much fainter than [background], so the timer stays about as dark as
  /// a movie theater needs: an ellipse 110% of the width by 40% of the
  /// height, centered at the top.
  late final Gradient timerBackground = RadialGradient(
    center: Alignment.topCenter,
    radius: 1,
    colors: [_palette.timerGlow, _palette.background],
    stops: const [0, 1],
    transform: const EllipseGradientTransform(Alignment.topCenter, 1.1, 0.4),
  );

  late final Gradient card = _vertical(_palette.surfaceHigh, _palette.surface);

  /// The Switch movie sheet.
  late final Gradient sheet = _vertical(
    _palette.sheetTop,
    _palette.sheetBottom,
  );

  late final Gradient primaryButton = _vertical(
    _palette.accentFill,
    _palette.accentFillDeep,
  );

  /// The tab bar, round buttons and search field, over a backdrop blur.
  late final Gradient glass = _vertical(_palette.glass, _palette.glassDeep);

  /// [glass] without see-through, for when the blur is off.
  Gradient get glassSolid => card;

  /// The now-playing bar: brighter violet, so it stands apart from the list.
  late final Gradient glassAccent = _vertical(
    _palette.glassAccent,
    _palette.glassAccentDeep,
  );

  late final Gradient glassAccentSolid = _vertical(
    _palette.glassAccentSolid,
    _palette.glassAccentDeepSolid,
  );

  /// The dark fade over the content and under the bottom bars, so the glass
  /// stays readable over bright rows.
  late final Gradient bottomFade = _vertical(
    _palette.bottomFadeTop,
    _palette.bottomFadeBottom,
  );

  late final Gradient timerRing = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_palette.ringStart, _palette.ringEnd],
  );

  static LinearGradient _vertical(Color top, Color bottom) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [top, bottom],
  );

  /// A `BlendMode.dstIn` mask that keeps content up to [opaqueUntil] and
  /// hides it from [clearFrom], both fractions from the start to the end.
  static LinearGradient endFade({
    required double opaqueUntil,
    required double clearFrom,
  }) => LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: const [Colors.black, Colors.transparent],
    stops: [opaqueUntil, clearFrom],
  );

  /// A `BlendMode.dstIn` mask that fades content out towards its top and
  /// bottom edges, over [top] and [bottom] of its height. At 0 an edge stays
  /// fully visible.
  static LinearGradient verticalEdgeFade({
    required double top,
    required double bottom,
  }) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: const [
      Colors.transparent,
      Colors.black,
      Colors.black,
      Colors.transparent,
    ],
    stops: [0, top, 1 - bottom, 1],
  );
}
