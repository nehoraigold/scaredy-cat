import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_slide_controller.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

extension on TabSlideController {
  /// Starts a drag over pages 400 dp wide.
  void grab() => startDrag(pageWidth: 400);

  /// Drags pages 400 dp wide by [tabs] of their width.
  void dragTabs(double tabs) => dragBy(tabs * 400, pageWidth: 400);
}

void main() {
  late Duration slideDuration;
  setUp(() => slideDuration = AppMotion.move);

  /// A controller over [count] tabs, at rest on the first.
  TabSlideController create(WidgetTester tester, {int count = 2}) {
    final slide = TabSlideController(
      vsync: tester,
      count: count,
      slideDuration: () => slideDuration,
    );
    addTearDown(slide.dispose);
    return slide;
  }

  /// Starts what was asked for and stops [elapsed] into it.
  Future<void> run(WidgetTester tester, Duration elapsed) async {
    await tester.pump();
    await tester.pump(elapsed);
  }

  /// Waits out a slide, with the frame after its last one that ends it.
  Future<void> settle(WidgetTester tester) async {
    await run(tester, AppMotion.move);
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('a tap selects at once and tells listeners once', (tester) async {
    final slide = create(tester);
    final heard = <int>[];
    slide.addListener(() => heard.add(slide.selectedIndex));

    slide.slideTo(1);
    expect(slide.selectedIndex, 1);
    expect(slide.position.value, 0);
    await settle(tester);

    expect(slide.position.value, 1);
    expect(heard, [1]);
  });

  testWidgets('a swipe selects only when it settles', (tester) async {
    final slide = create(tester)
      ..grab()
      ..dragTabs(0.6)
      ..release(0);

    await run(tester, AppMotion.move ~/ 2);
    expect(slide.selectedIndex, 0);
    await settle(tester);

    expect(slide.selectedIndex, 1);
    expect(slide.position.value, 1);
  });

  testWidgets('a cut cancels a slide and selects in the same call', (
    tester,
  ) async {
    final slide = create(tester)..slideTo(1);
    await run(tester, AppMotion.move ~/ 2);

    slide.cutTo(0);
    expect(slide.position.value, 0);
    expect(slide.selectedIndex, 0);
    await settle(tester);

    expect(slide.position.value, 0);
    expect(slide.selectedIndex, 0);
  });

  testWidgets('a cut wins over a zero-length slide asked for just before it', (
    tester,
  ) async {
    slideDuration = Duration.zero;
    final slide = create(tester)
      ..slideTo(1)
      ..cutTo(0);

    await settle(tester);

    expect(slide.position.value, 0);
    expect(slide.selectedIndex, 0);
  });

  testWidgets('drag calls without a drag, and a touch at rest, do nothing', (
    tester,
  ) async {
    final slide = create(tester)
      ..hold()
      ..resume()
      ..dragTabs(0.6)
      ..release(1000)
      ..cancelDrag();

    await settle(tester);

    expect(slide.position.value, 0);
    expect(slide.selectedIndex, 0);
  });

  testWidgets('a drag never leaves the tabs', (tester) async {
    final slide = create(tester)
      ..grab()
      ..dragTabs(-0.5);
    expect(slide.position.value, 0);

    slide.dragTabs(1.5);
    expect(slide.position.value, 1);
  });

  testWidgets('a zero slide duration measures a drag without moving, then '
      'cuts', (tester) async {
    slideDuration = Duration.zero;
    final slide = create(tester)
      ..grab()
      ..dragTabs(0.6);
    expect(slide.position.value, 0);

    slide.release(0);
    await tester.pump();

    expect(slide.position.value, 1);
    expect(slide.selectedIndex, 1);
  });

  testWidgets('a drag that never moved lets a swipe settle finish', (
    tester,
  ) async {
    final slide = create(tester)
      ..grab()
      ..dragTabs(0.1)
      ..release(1000);
    await run(tester, AppMotion.move ~/ 10);
    expect(slide.position.value, lessThan(0.5));

    slide
      ..hold()
      ..grab()
      ..release(0);
    await settle(tester);

    expect(slide.selectedIndex, 1);
  });

  testWidgets('a tap slides straight across several tabs', (tester) async {
    final slide = create(tester, count: 3)..slideTo(2);

    await settle(tester);

    expect(slide.position.value, 2);
    expect(slide.selectedIndex, 2);
  });
}
