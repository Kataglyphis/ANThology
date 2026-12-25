@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:anthology_test_support/frame_timings.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _run(num average, int frames) => <String, dynamic>{
  'start': <String, dynamic>{
    'average_frame_build_time_millis': average,
    'frame_count': frames,
    'frame_build_times': <int>[average.round()],
  },
};

Map<String, dynamic> _start(Map<String, dynamic> timings) =>
    timings['start'] as Map<String, dynamic>;

void main() {
  group('medianTimings', () {
    test('one odd start does not decide the result', () {
      final Map<String, dynamic> result = medianTimings(<Map<String, dynamic>>[
        _run(44.3, 3),
        _run(5.8, 4),
        _run(10.6, 4),
      ]);
      expect(_start(result), <String, dynamic>{
        'average_frame_build_time_millis': 10.6,
        'frame_count': 4,
        'frame_build_times': <int>[44],
      });
    });

    test('a start that is slow most of the time stays slow', () {
      final Map<String, dynamic> result = medianTimings(<Map<String, dynamic>>[
        _run(5.8, 4),
        _run(44.3, 4),
        _run(40.1, 4),
      ]);
      expect(_start(result)['average_frame_build_time_millis'], 40.1);
    });

    test('one run is its own median, two meet in the middle', () {
      expect(medianTimings(<Map<String, dynamic>>[_run(7, 4)]), _run(7, 4));
      final Map<String, dynamic> two = medianTimings(<Map<String, dynamic>>[
        _run(4, 4),
        _run(8, 4),
      ]);
      expect(_start(two)['average_frame_build_time_millis'], 6);
    });
  });

  group('writeFrameTimings', () {
    late Directory folder;

    setUp(() => folder = Directory.systemTemp.createTempSync('frame_timings'));
    tearDown(() => folder.deleteSync(recursive: true));

    Map<String, dynamic> write(Map<String, dynamic> timings, {String? runs}) =>
        jsonDecode(
              writeFrameTimings(
                timings,
                runs: runs,
                path: '${folder.path}/out/perf/frontend.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;

    test('keeps the last run when no folder collects them', () {
      expect(write(_run(44, 3)), _run(44, 3));
      expect(write(_run(6, 4)), _run(6, 4));
    });

    test('holds the median of the runs in the folder', () {
      final String runs = '${folder.path}/runs';
      write(_run(44, 3), runs: runs);
      write(_run(6, 4), runs: runs);
      final Map<String, dynamic> result = write(_run(11, 4), runs: runs);
      expect(_start(result), <String, dynamic>{
        'average_frame_build_time_millis': 11,
        'frame_count': 4,
        'frame_build_times': <int>[44],
      });
      expect(Directory(runs).listSync(), hasLength(3));
    });
  });
}
