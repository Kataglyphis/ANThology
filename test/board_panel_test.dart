import 'package:anthology/Widgets/Device/board_panel.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const BoardPort _board = BoardPort(
  path: '/dev/ttyACM0',
  product: 'USB JTAG/serial debug unit',
  serialNumber: 'E8:06:90:9D:3E:78',
  espressif: true,
);
const BoardPort _adapter = BoardPort(path: '/dev/ttyS0');

/// The panel over [board], and what the visitor asked of it.
Future<List<Object?>> _pump(
  WidgetTester tester,
  BoardState board, {
  String? unavailable,
  bool adds = false,
  String language = 'en',
}) async {
  tester.view.physicalSize = const Size(900, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final List<Object?> asked = <Object?>[];
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      builder: anthologyMaterialBuilder,
      localizationsDelegates: anthologyLocalizationsDelegates,
      supportedLocales: AnthologyLocalizations.supportedLocales,
      home: Scaffold(
        body: BoardPanel(
          board: board,
          unavailable: unavailable,
          onChoose: asked.add,
          onRescan: () => asked.add('rescan'),
          onConnect: () => asked.add('connect'),
          onDisconnect: () => asked.add('disconnect'),
          onPing: () => asked.add('ping'),
          onLed: (int red, int green, int blue, int blinkMs) =>
              asked.add((red, green, blue, blinkMs)),
          onAdd: adds ? () => asked.add('add') : null,
        ),
      ),
    ),
  );
  return asked;
}

void main() {
  testWidgets('lists the ports and tells the chosen one', (
    WidgetTester tester,
  ) async {
    final List<Object?> asked = await _pump(
      tester,
      const BoardState(
        ports: <BoardPort>[_board, _adapter],
        chosen: '/dev/ttyACM0',
      ),
    );
    expect(
      find.text(
        'ESP32 · /dev/ttyACM0 · USB JTAG/serial debug unit · E8:06:90:9D:3E:78',
      ),
      findsOneWidget,
    );
    expect(find.text('1 Espressif board on 2 serial ports'), findsOneWidget);
    expect(find.text('Disconnected'), findsOneWidget);
    expect(find.text('Status LED'), findsNothing);
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('/dev/ttyS0 · Serial port').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Rescan serial ports'));
    await tester.tap(find.text('Connect'));
    expect(asked, <Object?>['/dev/ttyS0', 'rescan', 'connect']);
  });

  testWidgets('without a port there is nothing to connect to', (
    WidgetTester tester,
  ) async {
    final List<Object?> asked = await _pump(tester, const BoardState());
    expect(find.text('No serial port found'), findsOneWidget);
    await tester.tap(find.text('Connect'));
    expect(asked, isEmpty);
  });

  testWidgets('a browser asks for the board first', (
    WidgetTester tester,
  ) async {
    final List<Object?> asked = await _pump(
      tester,
      const BoardState(),
      adds: true,
    );
    expect(find.text('Connect'), findsNothing);
    await tester.tap(find.text('Add a board'));
    expect(asked, <Object?>['add']);
  });

  testWidgets('a connected board reports, and takes a colour and a ping', (
    WidgetTester tester,
  ) async {
    final List<Object?> asked = await _pump(
      tester,
      const BoardState(
        ports: <BoardPort>[_board],
        chosen: '/dev/ttyACM0',
        connected: true,
        firmware: '1.4.0',
        uptimeMs: 3723000,
        freeHeap: 204800,
        temperatureCentiC: 4215,
        buttonDown: true,
        detections: 3,
        camera: (hits: 2, permille: 874),
        pong: 7,
      ),
    );
    for (final String shown in <String>[
      'Connected',
      '1.4.0',
      '1h 2m',
      '200.0 KiB',
      '42.1 °C',
      'held down',
      '3',
      '2 hits, 87 %',
      '—',
    ]) {
      expect(find.text(shown), findsOneWidget, reason: shown);
    }
    await tester.tap(find.text('Ping (last id 7)'));
    await tester.tap(find.text('Apply'));
    await tester.tap(find.text('Pulse 0.5 s'));
    await tester.tap(find.text('Off'));
    await tester.tap(find.text('Disconnect'));
    expect(asked, <Object?>[
      'ping',
      (0, 0, 255, 0),
      (0, 0, 255, 500),
      (0, 0, 0, 0),
      'disconnect',
    ]);
    await tester.drag(find.byType(Slider).first, const Offset(400, 0));
    await tester.pump();
    final Container swatch = tester.widget(
      find.byKey(const Key('deviceLedSwatch')),
    );
    expect(
      (swatch.decoration! as BoxDecoration).color,
      const Color.fromARGB(255, 255, 0, 255),
    );
  });

  testWidgets('an error keeps the ports, a missing bridge hides them', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const BoardState(ports: <BoardPort>[_board], error: 'udev'),
    );
    expect(find.text('Error'), findsOneWidget);
    expect(find.text('udev'), findsOneWidget);
    expect(find.byType(DropdownButton<String>), findsOneWidget);
    await _pump(tester, const BoardState(), unavailable: 'No bridge here');
    expect(find.text('No bridge here'), findsOneWidget);
    expect(find.byType(DropdownButton<String>), findsNothing);
  });

  testWidgets('nothing can be pressed while the board has not answered', (
    WidgetTester tester,
  ) async {
    final List<Object?> asked = await _pump(
      tester,
      const BoardState(
        ports: <BoardPort>[_board],
        chosen: '/dev/ttyACM0',
        busy: true,
      ),
    );
    expect(find.text('Connecting…'), findsOneWidget);
    await tester.tap(find.text('Connect'));
    await tester.tap(find.byIcon(Icons.refresh));
    expect(asked, isEmpty);
  });

  for (final String language in <String>['de', 'fr']) {
    testWidgets('the figures have a decimal comma in $language', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        const BoardState(
          connected: true,
          freeHeap: 204800,
          temperatureCentiC: 4215,
        ),
        language: language,
      );
      expect(find.text('200,0 KiB'), findsOneWidget);
      expect(find.textContaining(RegExp(r'^42,[12] °C$')), findsOneWidget);
    });
  }
}
