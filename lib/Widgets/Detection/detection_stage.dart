import 'dart:typed_data';

import 'package:anthology/Widgets/Detection/class_names.dart';
import 'package:anthology/Widgets/Detection/detection_frame.dart';
import 'package:anthology/Widgets/Detection/detection_overlay.dart';
import 'package:anthology/Widgets/mode_header.dart' show pageStageHeight;
import 'package:anthology/Widgets/stage_start.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// An image with its boxes and labels drawn over it, in the same frame and overlay as the cameras.
class DetectionView extends StatelessWidget {
  const DetectionView({super.key, required this.image, required this.found});

  final Uint8List image;
  final OverlayFrame found;

  @override
  Widget build(BuildContext context) => DetectionFrame(
    aspectRatio: DetectionFrame.aspectOf(
      found.source.width,
      found.source.height,
    ),
    picture: Image.memory(image, fit: BoxFit.fill, gaplessPlayback: true),
    overlay: DetectionOverlay(frame: found),
  );
}

/// A picture with what was found in it, and that in one line.
typedef DetectedImage = ({Uint8List image, OverlayFrame found, String line});

/// A picture and what is known of it: side by side where both are in view at once, one below the other on a phone.
class StagePair extends StatelessWidget {
  const StagePair({super.key, required this.picture, required this.facts});

  /// Takes its own shape within the stage's height.
  final Widget picture;

  /// The words and controls that go with it, told whether they stand beside it.
  final List<Widget> Function(bool beside) facts;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: LayoutBuilder(
      builder: (BuildContext context, BoxConstraints stage) {
        final bool beside = stage.maxWidth >= 660;
        final Widget framed = ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: pageStageHeight(context) - (beside ? 32 : 180),
          ),
          child: ClipRect(child: picture),
        );
        final Widget words = Column(
          crossAxisAlignment: beside
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          spacing: 16,
          children: facts(beside),
        );
        return beside
            ? Row(
                children: <Widget>[
                  Expanded(child: Center(child: framed)),
                  const SizedBox(width: 24),
                  SizedBox(width: 276, child: words),
                ],
              )
            : Column(
                children: <Widget>[framed, const SizedBox(height: 16), words],
              );
      },
    ),
  );
}

/// The picture's place on a photo page: how to hand one over, then the picture, its boxes and what was found.
class DetectionStage extends StatelessWidget {
  const DetectionStage({
    super.key,
    required this.hint,
    required this.pickLabel,
    required this.onPick,
    required this.onExample,
    this.onCamera,
    this.pending,
    this.shown,
  });

  /// Where the picture stays and how to hand one over; shown before the first.
  final String hint;
  final String pickLabel;

  /// Null while no picture can be taken: a step runs, or nothing here can detect.
  final VoidCallback? onPick;
  final VoidCallback? onExample;

  /// Opens the live page; null where there is none.
  final VoidCallback? onCamera;

  /// The picture being looked at now; it covers the last result.
  final Uint8List? pending;
  final DetectedImage? shown;

  @override
  Widget build(BuildContext context) {
    final String language = Localizations.localeOf(context).languageCode;
    final Uint8List? looking = pending;
    final DetectedImage? result = looking == null ? shown : null;
    return Card(
      child: looking == null && result == null
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 56),
              child: StageStart(
                icon: Icons.add_photo_alternate_outlined,
                lines: <String>[hint],
                children: <Widget>[_steps(context, WrapAlignment.center)],
              ),
            )
          : StagePair(
              picture: result == null
                  ? Image.memory(
                      looking!,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    )
                  : DetectionView(image: result.image, found: result.found),
              facts: (bool beside) {
                final WrapAlignment along = beside
                    ? WrapAlignment.start
                    : WrapAlignment.center;
                return <Widget>[
                  if (looking != null) const LinearProgressIndicator(),
                  if (result != null) ...<Widget>[
                    Text(
                      key: const Key('detection-summary'),
                      result.line,
                      textAlign: beside ? TextAlign.start : TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (result.found.boxes.isNotEmpty)
                      Wrap(
                        alignment: along,
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          for (final box in result.found.boxes)
                            Chip(
                              label: Text(
                                '${className(box.label, language)} ${(box.score * 100).round()} %',
                              ),
                            ),
                        ],
                      ),
                  ],
                  _steps(context, along),
                ];
              },
            ),
    );
  }

  Widget _steps(BuildContext context, WrapAlignment along) {
    final l10n = AnthologyLocalizations.of(context)!;
    return Wrap(
      alignment: along,
      spacing: 12,
      runSpacing: 8,
      children: <Widget>[
        FilledButton.icon(
          key: const Key('detection-pick'),
          onPressed: onPick,
          icon: const Icon(Icons.image_outlined),
          label: Text(pickLabel),
        ),
        OutlinedButton(
          key: const Key('detection-example'),
          onPressed: onExample,
          child: Text(l10n.imageDetectionExample),
        ),
        if (onCamera != null)
          TextButton.icon(
            key: const Key('detection-camera'),
            onPressed: onCamera,
            icon: const Icon(Icons.videocam_outlined),
            label: Text(l10n.cameraDetectionStart),
          ),
      ],
    );
  }
}
