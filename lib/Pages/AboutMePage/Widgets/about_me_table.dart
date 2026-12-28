import 'package:anthology/Media/Image/sized_asset_image.dart';
import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:material_ui/material_ui.dart';
import 'package:anthology/Media/copy_text_button.dart';
import 'package:anthology/Media/email_button.dart';
import 'package:anthology/Pages/AboutMePage/Widgets/donation.dart';
import 'package:anthology/SocialMedia/social_media_widgets.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/user_settings.dart';

/// Portrait, name, bio, mail button, social links, a quotation and the donation block.
/// Requires [AnthologyLocalizations.delegate] on the enclosing [MaterialApp].
class AboutMeTable extends StatelessWidget {
  const AboutMeTable({
    super.key,
    required this.userSettings,
    this.links = const <Widget>[],
  });

  final UserSettings userSettings;

  /// What stands beside the mail button, or under it where the row has no room.
  final List<Widget> links;

  @override
  Widget build(BuildContext context) {
    final AnthologyLocalizations l10n = AnthologyLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final TextTheme text = theme.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ClipRRect(
          borderRadius: kataglyphisCorners,
          child: SizedAssetImage(
            userSettings.assetPathImgOfMe!,
            semanticLabel: userSettings.myName,
          ),
        ),
        const SizedBox(height: 24),
        Semantics(
          container: true,
          header: true,
          child: Text(userSettings.myName!, style: text.displaySmall),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.shortDescriptionTextMyPersona,
          style: text.bodyLarge?.copyWith(height: 1.55),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: <Widget>[
            EMailButton(
              title: l10n.mailMe,
              eMail: userSettings.businessEmail!,
              firstName: userSettings.firstName!,
            ),
            ...links,
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Flexible(
              // Not a SelectableText: that is one more target for a finger, too low to hit, beside the copy button.
              child: SelectionArea(
                child: Text(
                  userSettings.businessEmail!,
                  style: text.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            CopyTextButton(
              text: userSettings.businessEmail!,
              tooltip: l10n.copyEmail,
              copiedTooltip: l10n.copied,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Transform.translate(
          // The first icon lines up with the text, its press area reaches past it.
          offset: const Offset(-12, 0),
          child: SocialMediaWidgets(
            alignment: WrapAlignment.start,
            socialMediaLinksConfig: userSettings.socialMediaLinksConfig!,
          ),
        ),
        const SizedBox(height: 20),
        DecoratedBox(
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: theme.colorScheme.primary, width: 3),
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 16),
            child: Text(
              userSettings.myQuotation!,
              style: text.bodyLarge?.copyWith(height: 1.55),
            ),
          ),
        ),
        const SizedBox(height: 32),
        const Donation(),
      ],
    );
  }
}
