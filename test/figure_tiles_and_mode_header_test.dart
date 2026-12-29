import 'package:anthology/Widgets/Figures/figure_tiles.dart';
import 'package:anthology/Widgets/Figures/titled_card.dart';
import 'package:anthology/Widgets/mode_header.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const List<Figure> _figures = <Figure>[
  (name: 'Frames', value: '120'),
  (name: 'Detection', value: '42 ms'),
  (name: 'CPU', value: '48 %'),
  (name: 'RAM', value: '2 GB'),
];

Future<void> _pump(WidgetTester tester, Widget child, double width) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  testWidgets('figures are tiles where three fit, and one list elsewhere', (
    WidgetTester tester,
  ) async {
    await _pump(tester, const FigureTiles(figures: _figures), 900);
    expect(find.byType(Card), findsNWidgets(4));
    expect(
      tester.getTopLeft(find.text('Frames')).dy,
      tester.getTopLeft(find.text('RAM')).dy,
    );
    await _pump(tester, const FigureTiles(figures: _figures), 400);
    expect(find.byType(Card), findsOneWidget);
    expect(find.text('42 ms'), findsOneWidget);
  });

  testWidgets('a titled card reads its hint between heading and content', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const TitledCard(title: 'Load', hint: 'in percent', child: Text('plot')),
      600,
    );
    final List<double> tops = <double>[
      for (final String text in <String>['Load', 'in percent', 'plot'])
        tester.getTopLeft(find.text(text)).dy,
    ];
    expect(tops, orderedEquals(tops.toList()..sort()));
  });

  testWidgets('a header switches between its modes and marks the open one', (
    WidgetTester tester,
  ) async {
    final List<String> chosen = <String>[];
    Widget header(double _) => ModeHeader<String>(
      title: 'Camera',
      modes: const <PageMode<String>>[
        (value: 'live', icon: Icon(Icons.videocam_outlined), label: 'Live'),
        (value: 'photo', icon: Icon(Icons.image_search), label: 'Photo'),
      ],
      mode: 'live',
      onSelected: chosen.add,
    );
    await _pump(tester, header(900), 900);
    expect(find.byIcon(Icons.image_search), findsOneWidget);
    await tester.tap(find.text('Photo'));
    expect(chosen, <String>['photo']);
    final SegmentedButton<String> button = tester.widget(
      find.byType(SegmentedButton<String>),
    );
    expect(button.selected, <String>{'live'});
    await _pump(tester, header(400), 400);
    expect(
      find.byIcon(Icons.image_search),
      findsNothing,
      reason: 'a phone has no room for icons',
    );
  });

  testWidgets('a header with one mode has no switch', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const ModeHeader<String>(
        title: 'Profiling',
        modes: <PageMode<String>>[
          (value: 'live', icon: Icon(Icons.videocam_outlined), label: 'Live'),
        ],
      ),
      900,
    );
    expect(find.text('Profiling'), findsOneWidget);
    expect(find.byType(SegmentedButton<String>), findsNothing);
  });
}
