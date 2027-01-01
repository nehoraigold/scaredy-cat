import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_card.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_message.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../find_glyph.dart';
import 'component_harness.dart';

final _turnOn = find.text(NotificationStatusMessage.turnOnLabel);

Future<void> _pumpCard(
  WidgetTester tester,
  BackgroundWarningAccess access, {
  VoidCallback? onTurnOn,
}) => pumpComponent(
  tester,
  NotificationStatusCard(access: access, onTurnOn: onTurnOn ?? () {}),
);

Finder get _liveRegion => find.descendant(
  of: find.byType(NotificationStatusCard),
  matching: find.byWidgetPredicate(
    (widget) => widget is Semantics && (widget.properties.liveRegion ?? false),
  ),
);

const _shown = [
  BackgroundWarningAccess.notRequested,
  BackgroundWarningAccess.denied,
];

void main() {
  for (final access in _shown) {
    testWidgets('AC-24: ${access.name} is a live region with icon and words', (
      tester,
    ) async {
      await _pumpCard(tester, access);
      final message = NotificationStatusMessage.of(access)!;

      expect(_liveRegion, findsOneWidget);
      expect(find.text(message.text), findsOneWidget);
      expect(findGlyph(message.glyph), findsOneWidget);
    });

    testWidgets(
      'AC-24: the button shows only when not asked (${access.name})',
      (tester) async {
        await _pumpCard(tester, access);

        expect(
          _turnOn,
          access == BackgroundWarningAccess.notRequested
              ? findsOneWidget
              : findsNothing,
        );
      },
    );
  }

  testWidgets('AC-23: the button calls onTurnOn once per tap', (tester) async {
    var taps = 0;
    await _pumpCard(
      tester,
      BackgroundWarningAccess.notRequested,
      onTurnOn: () => taps++,
    );

    await tester.tap(_turnOn);

    expect(taps, 1);
  });

  testWidgets('AC-24: denied is said in words, colored as a warning', (
    tester,
  ) async {
    await _pumpCard(tester, BackgroundWarningAccess.denied);
    const message = NotificationStatusMessage.denied;
    final scheme = appTheme(tester, find.byType(StatusCard)).colorScheme;

    expect(message.text, contains('off'));
    expect(
      tester.widget<GlyphIcon>(findGlyph(message.glyph)).color,
      scheme.error,
    );
    expect(
      tester.widget<Text>(find.text(message.text)).style?.color,
      scheme.error,
    );
  });

  for (final access in [
    BackgroundWarningAccess.unsupported,
    BackgroundWarningAccess.allowed,
  ]) {
    testWidgets('AC-25: ${access.name} shows no card', (tester) async {
      await _pumpCard(tester, access);

      expect(find.byType(StatusCard), findsNothing);
    });
  }

  testWidgets('AC-30: at 200% text it wraps and the button is 56 dp+', (
    tester,
  ) async {
    // The Movie page scrolls, so the card may grow past one screen.
    await pumpComponent(
      tester,
      SingleChildScrollView(
        child: NotificationStatusCard(
          access: BackgroundWarningAccess.notRequested,
          onTurnOn: () {},
        ),
      ),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    final button = tester.getSize(find.byType(OutlinedButton));
    expect(button.height, greaterThanOrEqualTo(AppSizes.actionButton));
    expect(button.height, greaterThanOrEqualTo(56));
  });

  testWidgets('AC-31: with reduce-motion the swap is instant', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pumpCard(tester, BackgroundWarningAccess.notRequested);

    final switchers = tester.widgetList<AnimatedSwitcher>(
      find.byType(AnimatedSwitcher),
    );
    expect(switchers, isNotEmpty);
    expect(
      switchers.map((switcher) => switcher.duration),
      everyElement(Duration.zero),
    );
  });
}
