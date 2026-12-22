import 'package:anthology/Url/browser_helper.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The way from the app to its documentation site, in the app bar; [compact] leaves the icon alone on a phone.
class DocsButton extends StatelessWidget {
  const DocsButton({super.key, required this.url, this.compact = false});

  final String url;
  final bool compact;

  void _open() {
    final Uri docs = Uri.parse(url);
    BrowserHelper.launchInBrowser(
      ExternalLinkConfig(host: docs.host, path: docs.path),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String label = AnthologyLocalizations.of(context)!.documentation;
    const Icon icon = Icon(Icons.menu_book_outlined);
    return compact
        ? IconButton(tooltip: label, onPressed: _open, icon: icon)
        : TextButton.icon(onPressed: _open, icon: icon, label: Text(label));
  }
}
