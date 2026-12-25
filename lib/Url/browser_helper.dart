import 'package:anthology/Url/external_link_config.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:developer' as developer;

class BrowserHelper {
  static Future<void> launchInBrowser(ExternalLinkConfig link) =>
      open(Uri(scheme: 'https', host: link.host, path: link.path));

  /// Opens the whole address, with its query and fragment, in the visitor's browser.
  static Future<void> open(Uri url) async {
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      developer.log('Could not launch $url');
    }
  }
}
