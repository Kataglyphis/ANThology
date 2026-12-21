import 'package:flutter_test/flutter_test.dart';

import 'package:anthology/Routing/closest_route.dart';

const List<String> _routes = <String>[
  '/landingPage',
  '/aboutMe',
  '/colony',
  '/neurons',
  '/impressum',
];

void main() {
  test('a typo finds the page that was meant', () {
    expect(closestRoute('/colonie', _routes), '/colony');
    expect(closestRoute('/impresum', _routes), '/impressum');
    expect(closestRoute('/neuron', _routes), '/neurons');
  });

  test('case does not count', () {
    expect(closestRoute('/aboutme', _routes), '/aboutMe');
    expect(closestRoute('/LANDINGPAGE', _routes), '/landingPage');
  });

  test('a path like no page finds nothing', () {
    expect(closestRoute('/xyz', _routes), isNull);
    expect(closestRoute('/wp-admin/setup-config.php', _routes), isNull);
    expect(closestRoute('/', _routes), isNull);
  });

  test('the nearest of two candidates wins', () {
    expect(closestRoute('/blogs', <String>['/blog', '/blogs2']), '/blog');
  });
}
