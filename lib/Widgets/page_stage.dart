import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A page's main card, such as a conversation: as tall as its [StageRoom] has left below what stands above the card.
class PageStage extends SingleChildRenderObjectWidget {
  const PageStage({super.key, required Widget super.child});

  /// Where less than this is left, the page scrolls: a message field with some lines of the conversation above it.
  static const double least = 240;

  /// On a tall screen what stands below the card stays in view.
  static const double most = 760;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPageStage();
}

/// All that a page scrolls, with one [PageStage] anywhere in it.
class StageRoom extends SingleChildRenderObjectWidget {
  const StageRoom({super.key, required this.end, required Widget super.child});

  /// How far below the top of [child] the stage ends: the height of the page's view without its margin.
  final double end;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStageRoom(end);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderStageRoom).end = end;
}

class _RenderStageRoom extends RenderProxyBox {
  _RenderStageRoom(this._end);

  double _end;
  set end(double end) {
    if (end == _end) return;
    _end = end;
    markNeedsLayout();
  }

  _RenderPageStage? stage;

  @override
  void performLayout() {
    super.performLayout();
    final _RenderPageStage? stage = this.stage;
    if (stage == null) return;
    // Known only now, and in the same frame: nothing above the stage moves with the stage's height.
    final double top = MatrixUtils.transformPoint(
      stage.getTransformTo(this),
      Offset.zero,
    ).dy;
    final double height = (_end - top).clamp(PageStage.least, PageStage.most);
    if (height == stage.height) return;
    invokeLayoutCallback<BoxConstraints>((_) => stage.height = height);
    super.performLayout();
  }
}

class _RenderPageStage extends RenderConstrainedBox {
  _RenderPageStage()
    : super(
        additionalConstraints: const BoxConstraints.tightFor(
          height: PageStage.least,
        ),
      );

  double get height => additionalConstraints.minHeight;
  set height(double height) =>
      additionalConstraints = BoxConstraints.tightFor(height: height);

  _RenderStageRoom? _room;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    RenderObject? above = parent;
    while (above != null && above is! _RenderStageRoom) {
      above = above.parent;
    }
    _room = (above as _RenderStageRoom?)?..stage = this;
  }

  @override
  void detach() {
    if (_room?.stage == this) _room!.stage = null;
    _room = null;
    super.detach();
  }
}
