import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:material_ui/material_ui.dart';

/// A section's heading under a short bar in the theme's primary colour.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key, this.style});

  final String text;

  /// Defaults to the text theme's headlineLarge.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: kataglyphisCorners,
          ),
        ),
        const SizedBox(height: 14),
        Semantics(
          header: true,
          child: Text(text, style: style ?? theme.textTheme.headlineLarge),
        ),
      ],
    );
  }
}
