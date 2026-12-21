import 'package:anthology/Pages/DataPage/BlockOverviewPage/block_overview_page.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:flutter_test/flutter_test.dart';

BlogPageConfig _post(String route, String title, String date) =>
    BlogPageConfig.fromJsonFile(<String, dynamic>{
      'routingName': route,
      'shortDescriptionEN': title,
      'shortDescriptionDE': title,
      'filePath': 'assets/documents/blog$route.md',
      'imageDir': 'assets/images$route',
      'githubRepo': '/repo',
      'landingPageAlignment': 'left',
      'landingPageEntryImagePath': 'assets/images$route/entry.jpg',
      'lastModified': date,
      'fileTitle': 'post.pdf',
      'fileAdditionalInfo': 'PDF',
      'fileBaseDir': 'assets/documents/blog/',
    });

void main() {
  final List<BlogPageConfig> posts = <BlogPageConfig>[
    _post('/b', 'Beta', '03.04.2024'),
    _post('/a', 'alpha', '01.12.2025'),
    _post('/c', 'Gamma', 'soon'),
    _post('/d', 'Delta', '03.04.2024'),
  ];
  List<String> routes(BlogOrder order) => BlockOverviewPage.sorted(
    posts,
    order,
    (BlogPageConfig p) => p.shortDescriptionEN,
  ).map((BlogPageConfig p) => p.routingName).toList();

  test('reads the settings\' dd.MM.yyyy dates', () {
    expect(BlockOverviewPage.parseDate('03.04.2024'), DateTime(2024, 4, 3));
    expect(BlockOverviewPage.parseDate('soon'), isNull);
    expect(BlockOverviewPage.parseDate('1.2'), isNull);
  });

  test('newest first; equal dates keep their order; no date goes last', () {
    expect(routes(BlogOrder.newest), <String>['/a', '/b', '/d', '/c']);
  });

  test('by title ignores case', () {
    expect(routes(BlogOrder.title), <String>['/a', '/b', '/d', '/c']);
  });
}
