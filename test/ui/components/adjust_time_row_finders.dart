import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/adjust_time_button.dart';
import 'package:scaredy_cat/ui/components/glass_surface.dart';

/// The visible labels, with the mockups' minus sign (U+2212).
const adjustLabels = ['−30 s', '−15 s', '+15 s', '+30 s'];

/// The adjust-time button showing [label].
Finder adjustButton(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byType(AdjustTimeButton),
);

/// How many rows the adjust-time buttons are in.
int adjustRowCount(WidgetTester tester) =>
    {for (final label in adjustLabels) tester.getCenter(adjustButton(label)).dy}
        .length;

/// Whether the button showing [label] takes taps: its glass has a tap
/// target only when enabled.
bool isAdjustEnabled(WidgetTester tester, String label) =>
    tester
        .widget<GlassSurface>(
          find.descendant(
            of: adjustButton(label),
            matching: find.byType(GlassSurface),
          ),
        )
        .onTap !=
    null;
