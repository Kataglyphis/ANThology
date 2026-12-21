import 'package:material_ui/material_ui.dart';

/// Fades its child in while it rises a few pixels, once, after [delay]; still when the system asks for less motion.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.distance = 18,
  });

  final Widget child;
  final Duration delay;

  /// How far below its place, in logical pixels, the child starts.
  final double distance;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  static const Duration _length = Duration(milliseconds: 650);

  // The delay is the start of an interval, not a timer: a test that ends early leaves nothing pending.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.delay + _length,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMicroseconds / (widget.delay + _length).inMicroseconds,
      1,
      curve: Curves.easeOutCubic,
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeRise(
    animation: _curve,
    distance: widget.distance,
    child: widget.child,
  );
}

/// Opacity and a short rise driven by [animation], drawn from one cached picture of [child].
///
/// The fade only changes a layer's alpha and the rise only a transform, so [child] is painted once, not every frame.
class FadeRise extends StatelessWidget {
  const FadeRise({
    super.key,
    required this.animation,
    required this.child,
    this.distance = 18,
  });

  final Animation<double> animation;
  final Widget child;
  final double distance;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: AnimatedBuilder(
        animation: animation,
        child: RepaintBoundary(child: child),
        builder: (BuildContext context, Widget? child) => Transform.translate(
          offset: Offset(0, distance * (1 - animation.value)),
          child: child,
        ),
      ),
    );
  }
}
