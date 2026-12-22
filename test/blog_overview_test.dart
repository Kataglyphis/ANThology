import 'package:anthology/Pages/DataPage/BlockOverviewPage/block_overview_page.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/blog_post.dart';

void main() {
  final List<BlogPageConfig> posts = <BlogPageConfig>[
    blogPost('/b', 'Beta', '03.04.2024'),
    blogPost('/a', 'alpha', '01.12.2025'),
    blogPost('/c', 'Gamma', 'soon'),
    blogPost('/d', 'Delta', '03.04.2024'),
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
