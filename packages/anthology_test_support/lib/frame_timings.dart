import 'dart:convert';
import 'dart:io';

const JsonEncoder _json = JsonEncoder.withIndent('  ');

/// Writes [timings] to [path], where the hub's `frontend-perf-report` action finds them, and returns the file.
///
/// With [runs], a folder of its own, each call adds its timings there and the file holds the median of all of them.
File writeFrameTimings(
  Map<String, dynamic> timings, {
  String? runs,
  String path = 'out/perf/frontend.json',
}) {
  Map<String, dynamic> result = timings;
  if (runs != null) {
    final Directory folder = Directory(runs)..createSync(recursive: true);
    final int count = folder.listSync().length + 1;
    File('$runs/$count.json').writeAsStringSync(_json.convert(timings));
    result = medianTimings(<Map<String, dynamic>>[
      for (int run = 1; run <= count; run++)
        jsonDecode(File('$runs/$run.json').readAsStringSync())
            as Map<String, dynamic>,
    ]);
  }
  return File(path)
    ..createSync(recursive: true)
    ..writeAsStringSync(_json.convert(result));
}

/// One result out of several [runs] of the same measurement: each number is the median of the runs that have it, anything
/// else, such as the list of single frames, the first run's.
Map<String, dynamic> medianTimings(List<Map<String, dynamic>> runs) =>
    <String, dynamic>{
      for (final String key in <String>{
        for (final Map<String, dynamic> run in runs) ...run.keys,
      })
        key: _median(<Object?>[
          for (final Map<String, dynamic> run in runs)
            if (run.containsKey(key)) run[key],
        ]),
    };

Object? _median(List<Object?> values) {
  if (values.every((Object? value) => value is Map<String, dynamic>)) {
    return medianTimings(values.cast<Map<String, dynamic>>());
  }
  if (!values.every((Object? value) => value is num)) return values.first;
  final List<num> sorted = values.cast<num>().toList()..sort();
  final int middle = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[middle]
      : (sorted[middle - 1] + sorted[middle]) / 2;
}
