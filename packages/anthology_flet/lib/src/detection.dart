import 'dart:typed_data';

import 'package:anthology/Widgets/Detection/detection_frame.dart';
import 'package:anthology/Widgets/Detection/detection_overlay.dart';
import 'package:anthology/Widgets/Detection/detection_stage.dart';
import 'package:flet/flet.dart';
import 'package:material_ui/material_ui.dart';

/// The boxes of [control]: `size` is the picture's `[width, height]`, and `boxes` holds
/// `[left, top, right, bottom, class name, score]` in its pixels.
OverlayFrame overlayFrameOf(Control control) {
  final List<double> size = _numbers(control.get<List<dynamic>>('size'));
  return OverlayFrame(
    source: size.length == 2 ? Size(size[0], size[1]) : Size.zero,
    boxes: <OverlayBox>[
      for (final dynamic box
          in control.get<List<dynamic>>('boxes') ?? const <dynamic>[])
        OverlayBox(
          rect: Rect.fromLTRB(
            (box[0] as num).toDouble(),
            (box[1] as num).toDouble(),
            (box[2] as num).toDouble(),
            (box[3] as num).toDouble(),
          ),
          label: '${box[4]}',
          score: (box[5] as num).toDouble(),
        ),
    ],
  );
}

List<double> _numbers(List<dynamic>? values) => <double>[
  for (final dynamic value in values ?? const <dynamic>[])
    (value as num).toDouble(),
];

/// A live picture with its boxes over it: Python streams the picture into `content` and tells the boxes beside it.
class DetectionFrameControl extends StatelessWidget {
  const DetectionFrameControl({super.key, required this.control});

  final Control control;

  @override
  Widget build(BuildContext context) {
    final OverlayFrame frame = overlayFrameOf(control);
    return LayoutControl(
      control: control,
      child: Center(
        child: DetectionFrame(
          aspectRatio: DetectionFrame.aspectOf(
            frame.source.width,
            frame.source.height,
          ),
          picture: control.buildWidget('content') ?? const SizedBox.shrink(),
          overlay: DetectionOverlay(frame: frame),
        ),
      ),
    );
  }
}

/// The photo page's card: how to hand a picture over, then the picture, its boxes and what was found.
class DetectionStageControl extends StatelessWidget {
  const DetectionStageControl({super.key, required this.control});

  final Control control;

  @override
  Widget build(BuildContext context) {
    final bool busy = control.getBool('busy', false)!;
    VoidCallback? tell(String event) =>
        busy ? null : () => control.triggerEvent(event);
    final Uint8List? image = control.get<Uint8List>('image');
    return LayoutControl(
      control: control,
      child: DetectionStage(
        hint: control.getString('hint', '')!,
        pickLabel: control.getString('pick_label', '')!,
        onPick: tell('pick'),
        onExample: tell('example'),
        // The live page opens while a picture is being looked at too; a program without one sets no `on_camera`.
        onCamera: control.hasEventHandler('camera')
            ? () => control.triggerEvent('camera')
            : null,
        pending: control.get<Uint8List>('pending'),
        shown: image == null
            ? null
            : (
                image: image,
                found: overlayFrameOf(control),
                line: control.getString('line', '')!,
              ),
      ),
    );
  }
}
