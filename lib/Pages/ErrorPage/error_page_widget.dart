import 'package:anthology/Media/Image/sized_asset_image.dart';
import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:material_ui/material_ui.dart';

/// The 404 page's animated picture.
class ErrorPageWidget extends StatelessWidget {
  const ErrorPageWidget({super.key});

  /// The animation, an 800x600 WebP of 100 frames.
  static const String imageAsset =
      'packages/anthology/assets/images/Pages/Error/error404.webp';

  /// What the dark theme multiplies the picture by: its white ground would glare on a dark page.
  static const Color darkDim = Color(0xFFCCCCCC);

  @override
  Widget build(BuildContext context) {
    const Widget image = SizedAssetImage(
      imageAsset,
      excludeFromSemantics: true,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: ClipRRect(
        borderRadius: kataglyphisCorners,
        child: Theme.of(context).brightness == Brightness.dark
            ? const ColorFiltered(
                colorFilter: ColorFilter.mode(darkDim, BlendMode.modulate),
                child: image,
              )
            : image,
      ),
    );
  }
}
