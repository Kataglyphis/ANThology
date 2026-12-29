import 'package:anthology/Widgets/Status/status_widgets.dart';
import 'package:flet/flet.dart';
import 'package:material_ui/material_ui.dart';

/// The tone by its name; an unknown one is neutral.
StatusTone parseTone(String? name) =>
    StatusTone.values.asNameMap()[name] ?? StatusTone.neutral;

/// An icon in the tone's colour beside its words.
class StatusLineControl extends StatelessWidget {
  const StatusLineControl({super.key, required this.control});

  final Control control;

  @override
  Widget build(BuildContext context) => LayoutControl(
    control: control,
    child: StatusLine(
      tone: parseTone(control.getString('tone')),
      icon: control.getIconData('icon'),
      text: control.getString('text', '')!,
      colorText: control.getBool('color_text', false)!,
    ),
  );
}

/// A boxed status with a line for whoever looks into it.
class StatusNoticeControl extends StatelessWidget {
  const StatusNoticeControl({super.key, required this.control});

  final Control control;

  @override
  Widget build(BuildContext context) => LayoutControl(
    control: control,
    child: StatusNotice(
      tone: parseTone(control.getString('tone')),
      icon: control.getIconData('icon'),
      detail: control.getString('detail'),
      lines: List<String>.from(
        control.get<List<dynamic>>('lines') ?? <String>[],
      ),
    ),
  );
}
