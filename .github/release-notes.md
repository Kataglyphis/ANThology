## Which package do I need?

| Your goal | Package in this source tag |
| --- | --- |
| UI, routing, themes, localization, and assets for a Flutter app | [`anthology`](https://github.com/Kataglyphis/ANThology/tree/v{version}) (repository root) |
| The same widgets in a Flet app written in Python | [`anthology_flet`](https://github.com/Kataglyphis/ANThology/tree/v{version}/packages/anthology_flet) |
| Dev-only widget, navigation, settings, and performance contracts | [`anthology_test_support`](https://github.com/Kataglyphis/ANThology/tree/v{version}/packages/anthology_test_support) |

**Choose the [v{version} source](https://github.com/Kataglyphis/ANThology/releases/tag/v{version}); this source-only release has no prebuilt release assets or `SHA256SUMS` file.** Consumers use these packages as path dependencies from `third_party/ANThology`. ANThology has no platform runner, so build a consuming app rather than looking for an app download.

- Test-support installation: [the `anthology_test_support` README](https://github.com/Kataglyphis/ANThology/blob/v{version}/packages/anthology_test_support/README.md) gives its exact `path:` dev dependency.
- Source setup: [Getting started](https://github.com/Kataglyphis/ANThology/blob/v{version}/docs/getting-started.md) covers the recursive clone, Flutter prerequisites, and checks. Replace the guide's `develop` branch with `v{version}` when cloning this release.
