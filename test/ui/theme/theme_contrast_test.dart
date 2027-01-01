import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import 'contrast_ratio.dart';

final _scheme = AppLook.standard.colorScheme;
const _textMinimum = 4.5;
const _fillMinimum = 3.0;

/// The brightest part of the screen background: the top of its gradient.
final _gradientTop = AppLook.standard.gradients.background.colors.first;

final _surfaces = <String, Color>{
  'surface': _scheme.surface,
  'surfaceContainer': _scheme.surfaceContainer,
  'surfaceContainerHigh': _scheme.surfaceContainerHigh,
  'surfaceContainerHighest': _scheme.surfaceContainerHighest,
  'the gradient top': _gradientTop,
};

final _textColors = <String, Color>{
  'onSurface': _scheme.onSurface,
  'onSurfaceVariant': _scheme.onSurfaceVariant,
  'secondary': _scheme.secondary,
  'tertiary': _scheme.tertiary,
  'error': _scheme.error,
};

/// Every text color and the background it sits on, by name.
final _textPairs = <String, (Color, Color)>{
  for (final MapEntry(key: surfaceName, value: surface) in _surfaces.entries)
    for (final MapEntry(key: textName, value: text) in _textColors.entries)
      '$textName on $surfaceName': (text, surface),
  'onError on error': (_scheme.onError, _scheme.error),
};

void main() {
  test('AC-7, #199 AC-20: every text pair reaches 4.5:1', () {
    _textPairs.forEach((pair, colors) {
      final ratio = contrastRatio(colors.$1, colors.$2);

      expect(
        ratio,
        greaterThanOrEqualTo(_textMinimum),
        reason: '$pair is ${ratio.toStringAsFixed(2)}:1',
      );
    });
  });

  test('#110 AC-12: the status card warning text reaches 4.5:1', () {
    final ratio = contrastRatio(_scheme.error, _scheme.surfaceContainer);

    expect(ratio, greaterThanOrEqualTo(_textMinimum));
  });

  test('#199 AC-19: white text on the violet fill and its gradient', () {
    for (final fill in [
      _scheme.primary,
      ...AppLook.standard.gradients.primaryButton.colors,
    ]) {
      final ratio = contrastRatio(_scheme.onPrimary, fill);

      expect(ratio, greaterThanOrEqualTo(_textMinimum), reason: '$fill');
    }
    expect(_scheme.onPrimary, const Color(0xFFFFFFFF));
  });

  test('#217 AC-42: white, muted, lilac and red text reach 4.5:1 on the '
      "card gradient's lightest stop", () {
    final cardTop = AppLook.standard.gradients.card.colors.first;
    for (final MapEntry(key: name, value: text) in {
      'onSurface': _scheme.onSurface,
      'onSurfaceVariant': _scheme.onSurfaceVariant,
      'secondary': _scheme.secondary,
      'error': _scheme.error,
    }.entries) {
      final ratio = contrastRatio(text, cardTop);

      expect(
        ratio,
        greaterThanOrEqualTo(_textMinimum),
        reason: '$name is ${ratio.toStringAsFixed(2)}:1',
      );
    }
    expect(cardTop, const Color(0xFF27173C));
  });

  test('#202 AC-45: the timer label, number and elapsed line reach 4.5:1 on '
      "the timer background's lightest stop", () {
    final glow = AppLook.standard.gradients.timerBackground.colors.first;
    for (final MapEntry(key: name, value: text) in {
      'onSurface': _scheme.onSurface,
      'onSurfaceVariant': _scheme.onSurfaceVariant,
      'error': _scheme.error,
    }.entries) {
      final ratio = contrastRatio(text, glow);

      expect(
        ratio,
        greaterThanOrEqualTo(_textMinimum),
        reason: '$name is ${ratio.toStringAsFixed(2)}:1',
      );
    }
  });

  test('#217 AC-42: the secondary button label reaches 4.5:1 on its fill '
      'over the background gradient top', () {
    final fill = Color.alphaBlend(
      AppLook.standard.surface.secondaryFill,
      _gradientTop,
    );

    expect(
      contrastRatio(_scheme.onSurface, fill),
      greaterThanOrEqualTo(_textMinimum),
    );
  });

  test("#201 AC-42: the sheet's body and heading reach 4.5:1 on its "
      'lightest stop', () {
    final sheetTop = AppLook.standard.gradients.sheet.colors.first;

    for (final text in [
      AppLook.standard.surface.sheetBody,
      _scheme.onSurface,
    ]) {
      expect(contrastRatio(text, sheetTop), greaterThanOrEqualTo(_textMinimum));
    }
    expect(sheetTop, const Color(0xFF321D4D));
  });

  test("#364 AC-57: Reset and the pills' labels reach 4.5:1 on the sheet", () {
    final sheetTop = AppLook.standard.gradients.sheet.colors.first;
    final plainPill = Color.alphaBlend(
      AppLook.standard.surface.secondaryFill,
      sheetTop,
    );
    final pairs = {
      'Reset': (_scheme.secondary, sheetTop),
      'a plain pill': (_scheme.onSurface, plainPill),
      'the selected pill': (_scheme.onPrimary, _scheme.primary),
    };

    pairs.forEach((name, colors) {
      final ratio = contrastRatio(colors.$1, colors.$2);

      expect(
        ratio,
        greaterThanOrEqualTo(_textMinimum),
        reason: '$name is ${ratio.toStringAsFixed(2)}:1',
      );
    });
  });

  // Only the page has a pressed tag: the sheet's tags aren't tappable.
  test('#394 AC-38: a content label reaches 4.5:1 on its tag over the page '
      'and the sheet, and on the pressed tag', () {
    final fill = AppLook.standard.surface.contentLabelFill;
    final onPage = Color.alphaBlend(fill, _gradientTop);
    final backgrounds = {
      'the page': onPage,
      'the page, pressed': Color.alphaBlend(
        AppLook.standard.surface.rowPressed,
        onPage,
      ),
      'the sheet': Color.alphaBlend(
        fill,
        AppLook.standard.gradients.sheet.colors.first,
      ),
    };

    backgrounds.forEach((name, background) {
      final ratio = contrastRatio(_scheme.secondary, background);

      expect(
        ratio,
        greaterThanOrEqualTo(_textMinimum),
        reason: 'on $name it is ${ratio.toStringAsFixed(2)}:1',
      );
    });
  });

  test('#199 AC-21: the violet fill is a fill only, at 3:1 on surface', () {
    final ratio = contrastRatio(_scheme.primary, _scheme.surface);

    expect(ratio, greaterThanOrEqualTo(_fillMinimum));
    expect(ratio, lessThan(_textMinimum), reason: 'AC-11 keeps it off text');
  });
}
