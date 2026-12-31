import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/timer/readout_line.dart';
import 'package:scaredy_cat/ui/formatting/durations/format_duration.dart';

/// The timer's "Elapsed 0:36:24" line.
class ElapsedLine extends StatelessWidget {
  const ElapsedLine(this.elapsed, {super.key});

  static const label = 'Elapsed';

  final Duration elapsed;

  @override
  Widget build(BuildContext context) =>
      ReadoutLine(label, value: formatDuration(elapsed));
}
