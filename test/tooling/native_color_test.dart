import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';

import 'native_color.dart';

void main() {
  test('AC-1, #376 AC-1: the expected colour comes from '
      'AppColors.background', () {
    expect(NativeColor.rgb(AppColors.background), 0x08060C);
    expect(NativeColor.rgba(AppColors.background), 0x08060CFF);
    expect(NativeColor.hex(AppColors.background), '#08060C');
  });

  test('AC-2: a translucent colour keeps its alpha in rgba only', () {
    const color = Color(0x80ABCDEF);

    expect(NativeColor.rgba(color), 0xABCDEF80);
    expect(NativeColor.rgb(color), 0xABCDEF);
    expect(NativeColor.hex(color), '#ABCDEF');
  });

  test('AC-3: hex is zero-padded to 6 digits', () {
    const color = Color(0xFF00000A);

    expect(NativeColor.hex(color), '#00000A');
    expect(NativeColor.rgb(color), 0x00000A);
  });

  test('AC-4: hex is upper case and rgba handles the boundaries', () {
    expect(NativeColor.hex(const Color(0xFFABCDEF)), '#ABCDEF');
    expect(NativeColor.rgba(const Color(0x00000000)), 0x00000000);
    expect(NativeColor.rgba(const Color(0xFFFFFFFF)), 0xFFFFFFFF);
  });

  test('AC-5: rgba bytes are R, G, B, A in order', () {
    const red = 0x12, green = 0x34, blue = 0x56, alpha = 0x78;
    const color = Color.fromARGB(alpha, red, green, blue);

    expect(NativeColor.rgba(color), 0x12345678);
    expect(
      NativeColor.rgba(color),
      red << 24 | green << 16 | blue << 8 | alpha,
    );
  });
}
