import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/step_picker_size.dart';

void main() {
  for (final (height, size) in [
    (544.0, StepPickerSize.compact),
    (679.9, StepPickerSize.compact),
    (680.0, StepPickerSize.regular),
    (844.0, StepPickerSize.regular),
  ]) {
    test('#517 AC-8: a height of $height gives the ${size.name} size', () {
      expect(StepPickerSize.forHeight(height), size);
    });
  }
}
