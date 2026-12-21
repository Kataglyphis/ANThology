import 'package:material_ui/material_ui.dart';

/// Runs once from 0 to 1 when first built and hands the value to [builder]; at 1 at once when the system asks for less motion.
class GrowIn extends StatelessWidget {
  const GrowIn({
    super.key,
    required this.builder,
    this.duration = const Duration(milliseconds: 1100),
  });

  final Widget Function(BuildContext context, double t) builder;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: still ? 1 : 0, end: 1),
      duration: still ? Duration.zero : duration,
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double t, Widget? _) =>
          builder(context, t),
    );
  }
}
