import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_name.dart';
import 'package:scaredy_cat/ui/components/screen_parts/app_header.dart';

import '../fakes/sample_movies.dart';
import 'app_harness.dart';

void main() {
  testWidgets('#127 AC-1: the Movies screen header says ScaredyCat', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await AppHarness(SampleMovies.two).pump(tester);

    final header = find.descendant(
      of: find.byType(AppHeader),
      matching: find.text(appName, findRichText: true),
    );
    expect(
      tester.getSemantics(header),
      isSemantics(label: 'ScaredyCat', isHeader: true),
    );
    expect(find.text(appName.toUpperCase(), findRichText: true), findsNothing);
    semantics.dispose();
  });

  testWidgets('#127 AC-2: the app title is appName, spelled ScaredyCat', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    expect(appName, 'ScaredyCat');
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).title, appName);
  });

  test('#163 AC-7: appName is Scaredy then Cat', () {
    expect(appNameLead, 'Scaredy');
    expect(appNameAccent, 'Cat');
    expect(appName, appNameLead + appNameAccent);
  });
}
