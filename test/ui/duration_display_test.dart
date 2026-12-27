import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/playback_progress.dart';

import '../fakes/sample_movies.dart';
import '../fakes/scare_visibilities.dart';

void main() {
  testWidgets('AC-6: a jump scare at 10 minutes shows as 0:10:00', (
    tester,
  ) async {
    final scare = SampleMovies.haunting.jumpScares.single;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: JumpScareTile(scare, visibility: revealEverything),
        ),
      ),
    );

    expect(find.text('0:10:00'), findsOneWidget);
    expect(find.text('Minor'), findsOneWidget);
  });

  testWidgets('AC-6: the elapsed time shows as h:mm:ss', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PlaybackProgress(
            progress: 0.5,
            elapsed: Duration(hours: 1, minutes: 2, seconds: 3),
          ),
        ),
      ),
    );

    expect(find.text('1:02:03'), findsOneWidget);
  });
}
