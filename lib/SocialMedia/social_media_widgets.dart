import 'package:material_ui/material_ui.dart';
import 'package:anthology/SocialMedia/Settings/social_media_settings.dart';
import 'package:anthology/Url/browser_helper.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// One icon per social link, in one line where the width allows it.
class SocialMediaWidgets extends StatelessWidget {
  const SocialMediaWidgets({
    super.key,
    required this.socialMediaLinksConfig,
    this.size,
    this.alignment = WrapAlignment.center,
  });

  final Map<String, ExternalLinkConfig> socialMediaLinksConfig;

  /// The icons' size; the theme's when null.
  final double? size;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: alignment,
    children: <Widget>[
      for (final MapEntry<String, ExternalLinkConfig> link
          in socialMediaLinksConfig.entries)
        IconButton(
          // The platform's name is what a screen reader says for its icon.
          tooltip: link.key,
          icon: FaIcon(socialMediaIcons[link.key], size: size),
          onPressed: () => BrowserHelper.launchInBrowser(link.value),
        ),
    ],
  );
}
