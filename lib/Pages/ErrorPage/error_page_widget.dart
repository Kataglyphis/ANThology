import 'package:anthology/Media/Image/sized_asset_image.dart';
import 'package:material_ui/material_ui.dart';

/// The 404 page's animated picture.
class ErrorPageWidget extends StatelessWidget {
  const ErrorPageWidget({super.key});

  /// The animation, an 800x600 WebP of 100 frames.
  static const String imageAsset =
      'packages/anthology/assets/images/Pages/Error/error404.webp';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedAssetImage(imageAsset, excludeFromSemantics: true),
    ),
  );
}
