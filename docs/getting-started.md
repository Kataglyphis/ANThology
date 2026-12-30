# Getting started

What ANThology needs, the Dart gate CI runs, what to try when things go wrong, and how its
dependencies move. Every command, with where it runs: [AGENTS.md § 5](../AGENTS.md#5-build-run-test).

## Prerequisites

[Install Flutter/Dart](https://docs.flutter.dev/get-started/install). CI takes Flutter from the
family image instead, and its version must satisfy the `flutter:` floor in `pubspec.yaml`.

The scripts under `scripts/` need the ANTfrastructure submodule.

```sh
git clone --recurse-submodules --branch develop https://github.com/Kataglyphis/ANThology.git
cd ANThology
bash scripts/run-dart-checks.sh   # the Dart gate CI runs: pub get, format, analyze, test
bash scripts/run-dart-checks.sh --test-platform chrome   # the same, the tests in Chrome
```

`ANTFRASTRUCTURE_DIR` points them at another checkout of the hub. When a tool is missing there, the
scripts print the path they tried and the command that fixes it.

## Tips

When things go wrong:

```sh
flutter clean
flutter pub get
flutter test
```

A package has no platform runner, so there is nothing to `flutter build` here; build one of the
apps that consume it.

## Application state and files

`KataglyphisAppShell` keeps its router and routed page states when the user changes language,
theme or window size. `AppAttributesScope` supplies the current settings to page builders.
Stateful widgets which cache asset content refresh it when their input path or locale changes.

`OpenButton` and `DownloadButton` share `FileActions`: browsers open or download the asset URL;
native apps extract bundle bytes and use the system application or save dialog. A failed action
shows a localized message. Tests can inject `FileActions` without opening another application.

`FileActions.pickFile` opens one file the user chooses: `file_selector`'s dialog natively (GTK on
Linux, `IFileOpenDialog` on Windows), an `<input type="file">` in the browser. It returns the name
and bytes, or `null` when the dialog is cancelled; Windows filters by extensions only.
`FileActionsScope` puts one `FileActions` under a whole app, so an integration test can answer the
dialog with `FakeFileActions` from `anthology_test_support`.

`FileActions.pickFolder` returns the path of a folder, and `FileActions.openPath` shows a file or folder in the program the
computer has for it; its failure names no path. A browser has no paths: it picks none and opens none.

The dev-only package under `packages/anthology_test_support` registers layout checks and taps the
real bottom navigation, brightness and language buttons. It measures contrast and frame times. It also
finds rounded corners. Consumers provide their app factory, route list and navigation target; see its
[README](https://github.com/Kataglyphis/ANThology/blob/develop/packages/anthology_test_support/README.md).

## Update checks

Import the helpers directly; there is no barrel export.
The conditional import selects the native implementation and the null-returning stub elsewhere.

```dart
import 'package:anthology/latest_release_stub.dart'
    if (dart.library.io) 'package:anthology/latest_release_io.dart';
import 'package:anthology/update_check.dart';

final check = UpdateCheck(
  installed: '1.2.3',
  latestReleasePage: Uri.parse(
    'https://github.com/OWNER/REPO/releases/latest',
  ),
  latestRelease: fetchLatestRelease,
);
```

`installed`, `latestReleasePage` and `latestRelease` are required.
`requestTimeout` defaults to ten seconds. Call `check.run()` each time the version page is visited.
Do not schedule it with a timer. Any non-throwing answer prevents another request from that checker.
A thrown error permits the next explicit `run()` to retry. Going offline never starts a retry by itself.

The native fetcher uses HEAD and reads the redirect's Location, not GitHub's API.
The fetcher owns its timeout, cancellation and transport cleanup. `UpdateCheck` adds no whole-attempt deadline.
Native response draining stays outside the request timeout.

Save and restore `enabled.value` in the app's persistent settings. ANThology does not persist opt-out.
Disabling prevents fetches without clearing `newer`. Re-enabling after success uses the cached answer.

## Pages, commands, settings and the owner's profile

- `ContentPage` lays out a page of an app's own content. Its `builder` learns whether the screen is wide.
- `CsvCollectionPage` shows a CSV file as a searchable table. A `CsvCollection` describes it: the title, the
  order of the rows and one `CsvColumn` for each column of the file. `CsvColumn.review` links a row to its review.
- `CommandPalette` goes into `KataglyphisAppShell.overlayBuilder`. `shared_commands.dart` builds the
  commands an app can take over: footer pages, posts, theme, languages and profiles. The app adds its own pages.
  Ctrl+K, Cmd+K or `CommandPalette.open` shows them, and `"paletteButton": true` in the app settings puts a button into the app bar.
- `SettingsLoader.loadShared` is for an app with posts. It reads `app_settings.json` and `blog_settings.json` in
  `assets/settings/`, the owner's profile, and one file of the app's own.
- `assets/documents/blog/shared_posts.json` describes the posts of this package. An app shows one with an entry in its
  `blog_settings.json`: `{"routingName": "/aiBlog", "shared": true}`. Files in the entry's `docsDesc` come before the
  shared ones. Any other field replaces the shared one.
- `parseKataglyphisProfile` reads `profile.json` of the
  [Kataglyphis repository](https://github.com/Kataglyphis/Kataglyphis). The app mounts that repository as a submodule
  at `third_party/Kataglyphis` and lists `profile/` and `profile/skills/` in its assets.

## Dependency upgrades

The Renovate GitHub App opens the upgrade pull requests; Dependabot is off. The local CLI reports
what is behind. How it works, `--apply`, the token and WSL:
[ANTfrastructure's `dependency-updates.md`](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/dependency-updates.md).

```sh
bash scripts/linux/renovate-local.sh                 # report (managers detected from the tree)
bash scripts/linux/renovate-local.sh --managers pub  # narrow it
```

With `--apply`, Renovate can update `pubspec.yaml` and the recorded
`third_party/ANTfrastructure` gitlink to its remote default tip. A real apply initializes a
missing pinned hub itself; a preview with `--apply --dry-run` never does, so initialize the submodule first.
