import 'dart:io';

import 'package:anthology_test_support/frame_timings.dart';
import 'package:integration_test/integration_test_driver.dart';

/// The driver's side of `registerPerformanceTests`: an app's `test_driver/perf_driver.dart` calls it.
///
/// It keeps the frame timings in `out/perf/frontend.json`. For the median of several drives, give each the same [runs]
/// folder, empty before the first.
Future<void> performanceDriver({String? runs}) => integrationDriver(
  responseDataCallback: (Map<String, dynamic>? data) async {
    if (data == null) return;
    final File out = writeFrameTimings(data, runs: runs);
    stdout.writeln('frame timings: ${out.path}');
  },
);
