import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

// The switch has no default, so it only compiles while the two cases cover
// every subtype.
String _describe(PreferenceStoreFailure failure) => switch (failure) {
  PreferenceReadFailure() => 'read',
  PreferenceWriteFailure() => 'write',
};

void main() {
  test('AC-8: a switch over read and write failures is exhaustive', () {
    expect(_describe(const PreferenceReadFailure()), 'read');
    expect(_describe(const PreferenceWriteFailure()), 'write');
  });

  test('every failure is an Exception', () {
    expect(const PreferenceReadFailure(), isA<Exception>());
    expect(const PreferenceWriteFailure(), isA<Exception>());
  });
}
