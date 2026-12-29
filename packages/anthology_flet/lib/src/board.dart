import 'package:anthology/Widgets/Device/board_panel.dart';
import 'package:flet/flet.dart';
import 'package:material_ui/material_ui.dart';

/// The ESP32-S3 board; Python holds the link, tells its state and hears what the visitor asks of it.
class BoardPanelControl extends StatelessWidget {
  const BoardPanelControl({super.key, required this.control});

  final Control control;

  BoardState _board() {
    final List<dynamic>? camera = control.get<List<dynamic>>('camera');
    return BoardState(
      ports: <BoardPort>[
        for (final dynamic port
            in control.get<List<dynamic>>('ports') ?? const <dynamic>[])
          BoardPort(
            path: '${port['path']}',
            product: port['product'] as String?,
            manufacturer: port['manufacturer'] as String?,
            serialNumber: port['serial_number'] as String?,
            espressif: port['espressif'] == true,
          ),
      ],
      chosen: control.getString('chosen'),
      busy: control.getBool('busy', false)!,
      connected: control.getBool('connected', false)!,
      error: control.getString('error'),
      firmware: control.getString('firmware'),
      mac: control.getString('mac'),
      uptimeMs: control.getInt('uptime_ms'),
      freeHeap: control.getInt('free_heap'),
      temperatureCentiC: control.getInt('temperature_centi_c'),
      buttonDown: control.getBool('button_down', false)!,
      detections: control.getInt('detections', 0)!,
      camera: camera == null
          ? null
          : (
              hits: (camera[0] as num).toInt(),
              permille: (camera[1] as num).toInt(),
            ),
      pong: control.getInt('pong', 0)!,
    );
  }

  @override
  Widget build(BuildContext context) => LayoutControl(
    control: control,
    child: BoardPanel(
      board: _board(),
      unavailable: control.getString('unavailable'),
      onChoose: (String? path) => control.triggerEvent('choose', path),
      onRescan: () => control.triggerEvent('rescan'),
      onConnect: () => control.triggerEvent('connect'),
      onDisconnect: () => control.triggerEvent('disconnect'),
      onPing: () => control.triggerEvent('ping'),
      onLed: (int red, int green, int blue, int blinkMs) =>
          control.triggerEvent('led', <int>[red, green, blue, blinkMs]),
    ),
  );
}
