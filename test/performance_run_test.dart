import 'package:anthology_test_support/performance_contract.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'the frame-time run starts the app, visits each tab three times and sets every width',
    (WidgetTester tester) async {
      final List<String> seen = <String>[];
      double? width;

      Widget app() => MaterialApp(
        home: LayoutBuilder(
          builder: (_, BoxConstraints constraints) {
            if (constraints.maxWidth != width) {
              width = constraints.maxWidth;
              seen.add('${width!.toInt()}');
            }
            return Scaffold(
              body: Row(
                children: <Widget>[
                  for (final (IconData icon, String name)
                      in const <(IconData, String)>[
                        (Icons.house_outlined, 'home'),
                        (Icons.tune_outlined, 'settings'),
                      ])
                    IconButton(
                      onPressed: () => seen.add(name),
                      icon: Icon(icon),
                    ),
                ],
              ),
            );
          },
        ),
      );

      final Map<String, List<String>> parts = <String, List<String>>{};
      await runPerformancePaths(
        tester,
        app: app,
        tabs: const <IconData>[Icons.tune_outlined, Icons.house_outlined],
        watch: (Future<void> Function() action, {required reportKey}) async {
          await action();
          parts[reportKey] = List<String>.of(seen);
          seen.clear();
        },
      );

      expect(parts, <String, List<String>>{
        'start': <String>['1100'],
        'page_switches': <String>[
          for (int round = 0; round < 3; round++) ...<String>[
            'settings',
            'home',
          ],
        ],
        'resizes': <String>[
          '800',
          '1200',
          '1600',
          '1250',
          '950',
          '600',
          '1100',
        ],
      });
    },
  );
}
