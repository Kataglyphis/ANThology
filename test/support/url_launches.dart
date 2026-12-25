import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Catches every address a widget opens in this test; [works] is what the platform answers.
List<String> recordUrlLaunches(WidgetTester tester, {bool works = true}) {
  const MethodChannel channel = MethodChannel(
    'plugins.flutter.io/url_launcher',
  );
  final List<String> opened = <String>[];
  final TestDefaultBinaryMessenger messenger =
      tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (MethodCall call) async {
    opened.add((call.arguments as Map<Object?, Object?>)['url']! as String);
    return works;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  return opened;
}
