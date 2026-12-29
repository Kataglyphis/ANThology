import 'package:anthology/Widgets/Status/status_widgets.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// A serial port as the system lists it.
@immutable
class BoardPort {
  const BoardPort({
    required this.path,
    this.product,
    this.manufacturer,
    this.serialNumber,
    this.espressif = false,
  });

  final String path;
  final String? product;
  final String? manufacturer;

  /// The MAC address, on an Espressif board.
  final String? serialNumber;
  final bool espressif;
}

/// What the app knows of its board and of the link to it.
@immutable
class BoardState {
  const BoardState({
    this.ports = const <BoardPort>[],
    this.chosen,
    this.busy = false,
    this.connected = false,
    this.error,
    this.firmware,
    this.mac,
    this.uptimeMs,
    this.freeHeap,
    this.temperatureCentiC,
    this.buttonDown = false,
    this.detections = 0,
    this.camera,
    this.pong = 0,
  });

  final List<BoardPort> ports;

  /// The path of the port to connect to, one of [ports].
  final String? chosen;

  /// The ports are being listed, or the board has not answered yet.
  final bool busy;
  final bool connected;

  /// What went wrong, in the system's own words.
  final String? error;
  final String? firmware;
  final String? mac;
  final int? uptimeMs;
  final int? freeHeap;
  final int? temperatureCentiC;
  final bool buttonDown;

  /// How many objects the app last told the board of.
  final int detections;

  /// What the board's own camera found; null for a board without one.
  final ({int hits, int permille})? camera;

  /// The id of the last answered ping; 0 before the first.
  final int pong;
}

/// The ESP32-S3 board: its port, what it reports, its status LED and a ping. The app holds the link.
class BoardPanel extends StatefulWidget {
  const BoardPanel({
    super.key,
    required this.board,
    required this.onChoose,
    required this.onRescan,
    required this.onConnect,
    required this.onDisconnect,
    required this.onPing,
    required this.onLed,
    this.onAdd,
    this.unavailable,
    this.flashes = true,
  });

  final BoardState board;
  final ValueChanged<String?> onChoose;
  final VoidCallback onRescan;
  final VoidCallback onConnect;
  final VoidCallback onDisconnect;
  final VoidCallback onPing;

  /// Sets the LED; it blinks every `blinkMs`, or stays lit at 0.
  final void Function(int red, int green, int blue, int blinkMs) onLed;

  /// Asks for a port where the platform grants them one by one, as Web Serial does; null where it lists them.
  final VoidCallback? onAdd;

  /// Why this build cannot reach a board; it takes the place of the port.
  final String? unavailable;

  /// Whether the app's camera flashes the board's LED.
  final bool flashes;

  @override
  State<BoardPanel> createState() => _BoardPanelState();
}

class _BoardPanelState extends State<BoardPanel> {
  double _red = 0;
  double _green = 0;
  double _blue = 255;

  @override
  Widget build(BuildContext context) {
    final BoardState board = widget.board;
    final AnthologyLocalizations l10n = AnthologyLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(l10n.deviceTitle, style: theme.textTheme.headlineSmall),
                _StatusChip(board: board),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              widget.flashes
                  ? '${l10n.deviceIntro} ${l10n.deviceIntroCamera}'
                  : l10n.deviceIntro,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            if (widget.unavailable case final String reason)
              StatusNotice(
                key: const Key('device-unavailable'),
                tone: StatusTone.neutral,
                icon: Icons.usb_off,
                lines: <String>[reason],
              )
            else ...<Widget>[
              _connection(board, l10n),
              if (board.error case final String error) ...<Widget>[
                const SizedBox(height: 12),
                StatusNotice.error(
                  l10n.deviceFailed,
                  icon: Icons.error_outline,
                  detail: error,
                ),
              ],
              if (board.connected) ...<Widget>[
                const Divider(height: 48),
                _telemetry(theme, board),
                const SizedBox(height: 24),
                _ledControls(),
              ],
            ],
          ],
        ),
      ),
    );
  }

  /// The port and what can be done with it. A browser lists no port before its chooser granted one, so there adding the
  /// board is the first step and the only one shown.
  Widget _connection(BoardState board, AnthologyLocalizations l10n) {
    final List<BoardPort> ports = board.ports;
    final VoidCallback? add = board.busy ? null : widget.onAdd;
    final bool adds = widget.onAdd != null;
    const Key addKey = Key('device-web-serial-add');
    const Icon addIcon = Icon(Icons.add_link);
    final bool first = ports.isEmpty && adds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: <Widget>[
        if (first)
          FilledButton.icon(
            key: addKey,
            onPressed: add,
            icon: addIcon,
            label: Text(l10n.deviceWebSerialAdd),
          )
        else
          Row(
            children: <Widget>[
              Expanded(child: _portPicker(board, l10n)),
              const SizedBox(width: 8),
              IconButton(
                tooltip: l10n.devicePortRescan,
                onPressed: board.busy ? null : widget.onRescan,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        Text(
          first
              ? l10n.deviceWebSerialHint
              : ports.isEmpty
              ? l10n.devicePortHint
              : l10n.devicePortCount(
                  ports.where((BoardPort port) => port.espressif).length,
                  ports.length,
                ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (!first)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              FilledButton.icon(
                onPressed: board.busy || board.chosen == null
                    ? null
                    : board.connected
                    ? widget.onDisconnect
                    : widget.onConnect,
                icon: Icon(board.connected ? Icons.link_off : Icons.link),
                label: Text(
                  board.connected ? l10n.deviceDisconnect : l10n.deviceConnect,
                ),
              ),
              if (adds)
                OutlinedButton.icon(
                  key: addKey,
                  onPressed: add,
                  icon: addIcon,
                  label: Text(l10n.deviceWebSerialAdd),
                ),
            ],
          ),
      ],
    );
  }

  Widget _portPicker(BoardState board, AnthologyLocalizations l10n) =>
      InputDecorator(
        decoration: InputDecoration(labelText: l10n.devicePort),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: board.chosen,
            isExpanded: true,
            isDense: true,
            hint: Text(
              board.ports.isEmpty ? l10n.devicePortNone : l10n.devicePortSelect,
            ),
            items: <DropdownMenuItem<String>>[
              for (final BoardPort port in board.ports)
                DropdownMenuItem<String>(
                  value: port.path,
                  child: Text(
                    _portLabel(port, l10n),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: board.busy ? null : widget.onChoose,
          ),
        ),
      );

  Widget _telemetry(ThemeData theme, BoardState board) {
    final AnthologyLocalizations l10n = AnthologyLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(l10n.boardHeading, style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 28,
          runSpacing: 12,
          children: <Widget>[
            _Info(label: 'Firmware', value: board.firmware ?? '—'),
            _Info(label: 'MAC', value: board.mac ?? '—'),
            _Info(
              label: l10n.deviceUptime,
              value: _formatUptime(board.uptimeMs),
            ),
            _Info(
              label: l10n.deviceFreeHeap,
              value: _formatHeap(board.freeHeap, l10n),
            ),
            _Info(
              label: l10n.deviceTemperature,
              value: _formatTemperature(board.temperatureCentiC, l10n),
            ),
            _Info(
              label: l10n.deviceBootButton,
              value: board.buttonDown
                  ? l10n.deviceButtonDown
                  : l10n.deviceButtonUp,
            ),
            _Info(label: l10n.deviceDetections, value: '${board.detections}'),
            if (board.camera case (:final int hits, :final int permille))
              _Info(
                label: l10n.deviceCamera,
                value: hits == 0
                    ? l10n.deviceCameraNothing
                    : l10n.deviceCameraHits(hits, (permille / 10).round()),
              ),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: widget.onPing,
          icon: const Icon(Icons.network_ping),
          label: Text(
            board.pong == 0 ? 'Ping' : l10n.devicePing('${board.pong}'),
          ),
        ),
      ],
    );
  }

  Widget _ledControls() {
    final AnthologyLocalizations l10n = AnthologyLocalizations.of(context)!;
    void send(int blinkMs) =>
        widget.onLed(_red.round(), _green.round(), _blue.round(), blinkMs);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              l10n.statusLedLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(width: 12),
            Container(
              key: const Key('deviceLedSwatch'),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: Color.fromARGB(
                  255,
                  _red.round(),
                  _green.round(),
                  _blue.round(),
                ),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(l10n.deviceLedNote, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        _LedSlider(
          label: 'R',
          value: _red,
          color: Colors.red,
          onChanged: (double value) => setState(() => _red = value),
        ),
        _LedSlider(
          label: 'G',
          value: _green,
          color: Colors.green,
          onChanged: (double value) => setState(() => _green = value),
        ),
        _LedSlider(
          label: 'B',
          value: _blue,
          color: Colors.blue,
          onChanged: (double value) => setState(() => _blue = value),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: <Widget>[
            FilledButton(
              onPressed: () => send(0),
              child: Text(l10n.applyButton),
            ),
            OutlinedButton(
              onPressed: () => send(500),
              child: Text(l10n.pulseButton),
            ),
            TextButton(
              onPressed: () => widget.onLed(0, 0, 0, 0),
              child: Text(l10n.offButton),
            ),
          ],
        ),
      ],
    );
  }

  String _portLabel(BoardPort port, AnthologyLocalizations l10n) {
    final String product = port.product ?? port.manufacturer ?? l10n.devicePort;
    final String mac = port.serialNumber ?? '';
    final String vendor = port.espressif ? 'ESP32 · ' : '';
    return '$vendor${port.path} · $product${mac.isEmpty ? '' : ' · $mac'}';
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        Text(value, style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}

class _LedSlider extends StatelessWidget {
  const _LedSlider({
    required this.label,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final double value;
  final Color color;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 20,
          child: Text(label, style: TextStyle(color: color)),
        ),
        Expanded(
          child: Slider(
            value: value,
            max: 255,
            divisions: 255,
            label: '${value.round()}',
            activeColor: color,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 36,
          child: Text('${value.round()}', textAlign: TextAlign.end),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.board});

  final BoardState board;

  @override
  Widget build(BuildContext context) {
    final AnthologyLocalizations l10n = AnthologyLocalizations.of(context)!;
    final (StatusTone tone, String label) = switch (board) {
      BoardState(connected: true) => (StatusTone.success, l10n.deviceConnected),
      BoardState(busy: true) => (StatusTone.neutral, l10n.deviceConnecting),
      BoardState(error: null) => (StatusTone.neutral, l10n.deviceDisconnected),
      _ => (StatusTone.error, l10n.deviceError),
    };
    return Chip(
      avatar: Icon(
        Icons.circle,
        size: 12,
        color: statusColors(context, tone).foreground,
      ),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}

String _formatUptime(int? milliseconds) {
  if (milliseconds == null) return '—';
  final int seconds = milliseconds ~/ 1000;
  if (seconds < 60) return '${seconds}s';
  final int minutes = seconds ~/ 60;
  if (minutes < 60) return '${minutes}m ${seconds % 60}s';
  return '${minutes ~/ 60}h ${minutes % 60}m';
}

String _formatHeap(int? bytes, AnthologyLocalizations l10n) {
  if (bytes == null || bytes == 0) return '—';
  return '${_oneDecimal(bytes / 1024, l10n)} KiB';
}

String _formatTemperature(int? centiCelsius, AnthologyLocalizations l10n) {
  if (centiCelsius == null || centiCelsius == 0) return '—';
  return '${_oneDecimal(centiCelsius / 100, l10n)} °C';
}

/// With a comma in German and French.
String _oneDecimal(double value, AnthologyLocalizations l10n) =>
    NumberFormat('0.0', l10n.localeName).format(value);
