import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Runs an action and keeps its frame timings under [reportKey], as the integration test binding does.
typedef FrameWatch =
    Future<void> Function(
      Future<void> Function() action, {
      required String reportKey,
    });

/// Registers the frame-time run of an app: its start, three rounds over [tabs], the icons of its navigation, and resizes.
///
/// For `flutter drive --profile`; `performanceDriver` writes down what it measured.
void registerPerformanceTests({
  required Widget Function() app,
  required List<IconData> tabs,
}) {
  final IntegrationTestWidgetsFlutterBinding binding =
      IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'start, page switches and resizes stay within their frame budgets',
    (WidgetTester tester) => runPerformancePaths(
      tester,
      app: app,
      tabs: tabs,
      watch: binding.watchPerformance,
    ),
  );
}

/// The paths of [registerPerformanceTests], each handed to [watch] under its key in the report.
@visibleForTesting
Future<void> runPerformancePaths(
  WidgetTester tester, {
  required Widget Function() app,
  required List<IconData> tabs,
  required FrameWatch watch,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1100, 800);
  addTearDown(tester.view.reset);

  await watch(() async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
  }, reportKey: 'start');

  // Each tab in turn, three rounds: a page switch must not rebuild the app.
  await watch(() async {
    for (int round = 0; round < 3; round++) {
      for (final IconData tab in tabs) {
        await tester.tap(find.byIcon(tab).first);
        await tester.pumpAndSettle();
      }
    }
  }, reportKey: 'page_switches');

  // Across both layout breakpoints and back, as a phone turns or a window is dragged.
  await watch(() async {
    for (final double width in <double>[
      800,
      1200,
      1600,
      1250,
      950,
      600,
      1100,
    ]) {
      tester.view.physicalSize = Size(width, 800);
      await tester.pumpAndSettle();
    }
  }, reportKey: 'resizes');
}
