import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:material_ui/material_ui.dart';
import 'package:anthology/l10n/anthology_localizations.dart';

/// Donation call-to-action: the PayPal code beside the mug it pays for.
/// Requires [AnthologyLocalizations.delegate] on the enclosing [MaterialApp], or it throws.
class Donation extends StatelessWidget {
  const Donation({super.key});

  static const String _images =
      'packages/anthology/assets/images/Pages/AboutMe';

  Widget _picture(String name, String? label) => ClipRRect(
    borderRadius: kataglyphisCorners,
    child: Image.asset(
      '$_images/$name',
      width: 120,
      height: 120,
      fit: BoxFit.cover,
      semanticLabel: label,
      excludeFromSemantics: label == null,
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        '${AnthologyLocalizations.of(context)!.spendCoffe} ☕',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: <Widget>[
          _picture('paypal.jpg', 'PayPal'),
          _picture('Coffee-removebg.png', null),
        ],
      ),
    ],
  );
}
