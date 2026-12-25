// The contract loads the app's real assets, and a browser test serves none to rootBundle.
@TestOn('vm')
library;

import 'package:anthology/Media/Markdown/markdown_page.dart';
import 'package:anthology/Pages/Home/Widgets/brightness_button.dart';
import 'package:anthology_test_support/app_contracts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A post as an app shows it: first its file, then the picture that the file names. Until both are there it says so in
/// words that nobody can read.
class _Post extends StatelessWidget {
  const _Post({required this.onComplete});

  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final Widget loading = Text(
      'loading',
      style: TextStyle(color: Theme.of(context).colorScheme.surface),
    );
    return FutureBuilder<List<Object>>(
      future: Future.wait<Object>(<Future<Object>>[
        rootBundle.loadString(
          'packages/anthology/assets/documents/blog/renderingBlogPageEn.md',
        ),
        bundledAssets(),
      ]),
      builder: (_, AsyncSnapshot<List<Object>> read) => !read.hasData
          ? loading
          : Image.asset(
              'packages/anthology/assets/images/logo.png',
              frameBuilder: (_, Widget picture, int? frame, _) {
                if (frame == null) return loading;
                onComplete();
                return Column(children: <Widget>[picture, const Text('read')]);
              },
            ),
    );
  }
}

void main() {
  int started = 0;
  final Set<int> complete = <int>{};

  Widget app() {
    final int run = ++started;
    final ValueNotifier<bool> bright = ValueNotifier<bool>(true);
    final GoRouter router = GoRouter(
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: BrightnessButton(
              message: 'Light or dark',
              handleBrightnessChange: (bool value) => bright.value = value,
            ),
          ),
        ),
        GoRoute(
          path: '/post',
          builder: (_, _) =>
              Scaffold(body: _Post(onComplete: () => complete.add(run))),
        ),
      ],
    );
    return ValueListenableBuilder<bool>(
      valueListenable: bright,
      builder: (_, bool bright, _) => MaterialApp.router(
        theme: ThemeData(
          brightness: bright ? Brightness.light : Brightness.dark,
        ),
        routerConfig: router,
      ),
    );
  }

  registerAppLayoutTests(
    app: app,
    routes: const <String>['/post'],
    cases: const <(Size, double)>[
      (Size(800, 1000), 1),
      (Size(1280, 900), 1),
      (Size(360, 800), 2),
    ],
    guidelines: true,
  );

  test('a page is complete in every run, not only in the first', () {
    expect(complete, <int>{1, 2, 3, 4, 5});
  });
}
