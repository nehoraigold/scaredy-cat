import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/warnings/create_warning_test.dart';
import 'package:scaredy_cat/application/warnings/warning_test_offer_dismissal.dart';
import 'package:scaredy_cat/application/warnings/warning_test_result_preference.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_permission.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';

import '../fakes/sample_movies.dart';
import '../ui/app_harness.dart';

T _read<T>(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<T>();

void main() {
  testWidgets('AC-28: the app provides the destination, both saved values '
      'and a fresh warning test per call', (tester) async {
    final app = AppHarness([SampleMovies.haunting])
      ..warningDestination = WarningDestination.phoneOrWatch;
    await app.preferenceStore.writeString(
      WarningTestResultPreference.key,
      value: WarningTestResult.feltOnWatch.name,
    );
    await app.preferenceStore.writeBool(
      WarningTestOfferDismissal.key,
      value: true,
    );
    await app.pump(tester);
    // The preferences are lazy: the first read builds and loads them.
    _read<WarningTestResultPreference>(tester);
    _read<WarningTestOfferDismissal>(tester);
    await tester.pump();

    expect(_read<WarningDestination>(tester), WarningDestination.phoneOrWatch);
    expect(
      _read<BackgroundWarningPermission>(tester),
      same(app.backgroundWarningPermission),
    );
    expect(
      _read<WarningTestResultPreference>(tester).result,
      WarningTestResult.feltOnWatch,
    );
    expect(_read<WarningTestOfferDismissal>(tester).isDismissed, isTrue);

    final visibilitiesBefore = app.createdVisibilities.length;
    final create = _read<CreateWarningTest>(tester);
    final first = create();
    final second = create();
    addTearDown(first.dispose);
    addTearDown(second.dispose);

    expect(first, isNot(same(second)));
    expect(app.createdVisibilities, hasLength(visibilitiesBefore + 2));
  });
}
