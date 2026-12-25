import 'package:anthology/Url/browser_helper.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/url_launches.dart';

void main() {
  testWidgets('an address opens with its query and fragment', (tester) async {
    final List<String> opened = recordUrlLaunches(tester);
    const String url = 'https://example.org/docs/a%20b?v=2&lang=de#start';
    await BrowserHelper.open(Uri.parse(url));
    expect(opened, <String>[url]);
  });

  testWidgets('a link of host and path opens over https', (tester) async {
    final List<String> opened = recordUrlLaunches(tester);
    await BrowserHelper.launchInBrowser(
      ExternalLinkConfig(host: 'github.com', path: 'Kataglyphis/ANThology'),
    );
    expect(opened, <String>['https://github.com/Kataglyphis/ANThology']);
  });

  testWidgets('an address nothing opens is no error for the page', (
    tester,
  ) async {
    recordUrlLaunches(tester, works: false);
    await BrowserHelper.open(Uri.parse('https://example.org'));
  });
}
