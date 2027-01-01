import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_palette.dart';
import 'package:scaredy_cat/ui/theme/ellipse_gradient_transform.dart';
import 'package:scaredy_cat/ui/theme/surface_depth.dart';

/// What each member of a look is, and what it should be for the look's
/// palette [p], written out by hand.
Map<String, (Object, Object)> lookRoles(AppLook look) {
  final p = look.palette;
  return {
    ..._schemeRoles(look.colorScheme, p),
    ..._surfaceRoles(look, p),
    ..._glassRoles(look, p),
    ..._timerRoles(look, p),
    ..._gradientRoles(look, p),
    ..._elevationRoles(look, p),
  };
}

const _clear = Color(0x00000000);

Map<String, (Object, Object)> _schemeRoles(ColorScheme s, AppPalette p) => {
  'primary': (s.primary, p.accentFill),
  'onPrimary': (s.onPrimary, p.textPrimary),
  'secondary': (s.secondary, p.accent),
  'onSecondary': (s.onSecondary, p.background),
  'tertiary': (s.tertiary, p.nameAccent),
  'onTertiary': (s.onTertiary, p.background),
  'error': (s.error, p.error),
  'onError': (s.onError, p.background),
  'surface': (s.surface, p.background),
  'surfaceContainerLowest': (s.surfaceContainerLowest, p.background),
  'surfaceContainerLow': (s.surfaceContainerLow, p.surface),
  'surfaceContainer': (s.surfaceContainer, p.surface),
  'surfaceContainerHigh': (s.surfaceContainerHigh, p.surface),
  'surfaceContainerHighest': (s.surfaceContainerHighest, p.surfaceHigh),
  'onSurface': (s.onSurface, p.textPrimary),
  'onSurfaceVariant': (s.onSurfaceVariant, p.textMuted),
  'outline': (s.outline, p.outline),
  'outlineVariant': (s.outlineVariant, p.outline),
  'surfaceTint': (s.surfaceTint, _clear),
  'shadow': (s.shadow, _clear),
};

Map<String, (Object, Object)> _surfaceRoles(AppLook look, AppPalette p) => {
  'hairline': (look.surface.hairline, p.hairline),
  'chevron': (look.surface.chevron, p.chevron),
  'rowPressed': (look.surface.rowPressed, p.tabPill),
  'glyphTile': (look.surface.glyphTile, p.glyphTile),
  'contentLabelFill': (look.surface.contentLabelFill, p.glyphTile),
  'secondaryFill': (look.surface.secondaryFill, p.secondaryFill),
  'secondaryEdge': (look.surface.secondaryEdge, p.secondaryEdge),
  'sheetBody': (look.surface.sheetBody, p.sheetBody),
  'scrim': (look.surface.scrim, p.scrim),
  'instruction': (look.surface.instruction, p.sheetBody),
  'selectorTrack': (look.surface.selectorTrack, p.selectorTrack),
  'selectorEdge': (look.surface.selectorEdge, p.cardHighlight),
  'selectorLabel': (look.surface.selectorLabel, p.sheetBody),
  'aboutBody': (look.surface.aboutBody, p.aboutBody),
  'scareDescription': (look.surface.scareDescription, p.aboutBody),
  'testDetail': (look.surface.testDetail, p.sheetBody),
  'stepBadge': (look.surface.stepBadge, p.stepBadge),
  'primaryPressed': (look.surface.primaryPressed, p.buttonPressed),
  'secondaryPressed': (look.surface.secondaryPressed, p.buttonPressed),
};

Map<String, (Object, Object)> _glassRoles(AppLook look, AppPalette p) => {
  'tabSelected': (look.glass.tabSelected, p.tabSelected),
  'tabUnselected': (look.glass.tabUnselected, p.tabUnselected),
  'tabPill': (look.glass.tabPill, p.tabPill),
  'onAccentMuted': (look.glass.onAccentMuted, p.onGlassAccentMuted),
  'ringTrack': (look.glass.ringTrack, p.nowPlayingRingTrack),
};

Map<String, (Object, Object)> _timerRoles(AppLook look, AppPalette p) => {
  'track': (look.timer.track, p.outline),
  'dot': (look.timer.dot, p.timerDot),
  'dotImminent': (look.timer.dotImminent, p.accent),
  'mark': (look.timer.mark, p.textPrimary),
  'knobRim': (look.timer.knobRim, p.textPrimary),
  'knobHalo': (look.timer.knobHalo, p.knobHalo),
  'skipDisabled': (look.timer.skipDisabled, p.skipDisabled),
};

Map<String, (Object, Object)> _gradientRoles(AppLook look, AppPalette p) {
  final g = look.gradients;
  return {
    'background gradient': (
      g.background,
      _glow(
        [p.backgroundGlow, p.backgroundMid, p.background],
        const [0, 0.55, 1],
        const EllipseGradientTransform(Alignment.topCenter, 1.2, 0.46),
      ),
    ),
    'timerBackground gradient': (
      g.timerBackground,
      _glow(
        [p.timerGlow, p.background],
        const [0, 1],
        const EllipseGradientTransform(Alignment.topCenter, 1.1, 0.4),
      ),
    ),
    'card gradient': (g.card, _down(p.surfaceHigh, p.surface)),
    'sheet gradient': (g.sheet, _down(p.sheetTop, p.sheetBottom)),
    'primaryButton gradient': (
      g.primaryButton,
      _down(p.accentFill, p.accentFillDeep),
    ),
    'glass gradient': (g.glass, _down(p.glass, p.glassDeep)),
    'glassSolid gradient': (g.glassSolid, _down(p.surfaceHigh, p.surface)),
    'glassAccent gradient': (
      g.glassAccent,
      _down(p.glassAccent, p.glassAccentDeep),
    ),
    'glassAccentSolid gradient': (
      g.glassAccentSolid,
      _down(p.glassAccentSolid, p.glassAccentDeepSolid),
    ),
    'bottomFade gradient': (
      g.bottomFade,
      _down(p.bottomFadeTop, p.bottomFadeBottom),
    ),
    'timerRing gradient': (
      g.timerRing,
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [p.ringStart, p.ringEnd],
      ),
    ),
  };
}

Map<String, (Object, Object)> _elevationRoles(AppLook look, AppPalette p) {
  final e = look.elevation;
  return {
    'glass depth': (
      _parts(e.glass),
      [_cast(p.shadow, 23.4, 10), p.glassHighlight],
    ),
    'card depth': (
      _parts(e.card),
      [_cast(p.cardShadow, 30.3, 16), p.cardHighlight],
    ),
    'button depth': (
      _parts(e.button),
      [_cast(p.shadow, 19.9, 10), p.buttonHighlight],
    ),
    'sheet depth': (
      _parts(e.sheet),
      [_cast(p.sheetShadow, 33.8, -10), p.sheetHighlight],
    ),
    'glassEdge': (e.glassEdge, BorderSide(color: p.glassEdge)),
    'glassAccentEdge': (
      e.glassAccentEdge,
      BorderSide(color: p.glassAccentEdge),
    ),
  };
}

/// [depth] as a list, because it has no equality of its own.
List<Object> _parts(SurfaceDepth depth) => [...depth.shadow, depth.highlight];

BoxShadow _cast(Color color, double blur, double down) => BoxShadow(
  color: color,
  blurRadius: blur,
  offset: Offset(0, down),
  blurStyle: BlurStyle.outer,
);

Gradient _down(Color top, Color bottom) => LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [top, bottom],
);

Gradient _glow(
  List<Color> colors,
  List<double> stops,
  GradientTransform transform,
) => RadialGradient(
  center: Alignment.topCenter,
  radius: 1,
  colors: colors,
  stops: stops,
  transform: transform,
);
