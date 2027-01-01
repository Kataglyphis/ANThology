# AGENTS.md

Rules and commands for coding agents and contributors in ANThology. The hub owns the family-wide rules,
such as reusing the hub before writing a helper, one-line why-comments, `rg` and Renovate. Read them in
[rules for every family repository](third_party/ANTfrastructure/AGENTS.md#rules-for-every-family-repository).

## 1. What this project is

The family's shared Flutter/Dart UI package, `anthology` in `pubspec.yaml`. OmniAccelerANT and
jotrockenmitlocken consume it as the path dependency `third_party/ANThology`. It holds the page shells,
routing, decoration and media widgets, the l10n catalogue and the assets both apps load.

| Path | What lives there |
| --- | --- |
| `lib/app_shell.dart`, `lib/app_settings.dart`, `lib/app_attributes.dart`, `lib/blog_page_config.dart` | The entry points an app wires its settings, attributes and blog config into |
| `lib/settings_loader.dart`, `lib/kataglyphis_profile.dart` | The settings, shared posts and owner profile apps boot from |
| `lib/locale_helpers.dart`, `lib/json_helpers.dart`, `lib/retried_load.dart`, `lib/word_search.dart` | Small helpers for both apps: German texts, required JSON fields, a load that is tried again, a search by words |
| `lib/update_check.dart`, `lib/latest_release_io.dart`, `lib/latest_release_stub.dart` | Generic update state and version logic, with native and stub release fetchers |
| `lib/Boot/` | `dismissBootOverlay()` for the hub's shared web shell; a no-op off the web |
| `lib/Licenses/` | `registerAnthologyLicenses()`, `registerFallbackFontLicenses()` and `registerAssetLicense()`: licence texts pub's NOTICES omits |
| `lib/Decoration/`, `lib/Layout/`, `lib/Media/`, `lib/Pages/`, `lib/Routing/`, `lib/SocialMedia/`, `lib/Url/`, `lib/Widgets/` | Decoration, layout, media and file widgets, the pages, go_router, social icons, links, chat, agent, detection, board and palette widgets, motion, back to top, reading progress |
| `lib/Theme/` | `kataglyphisTheme`, the family's look, which an app passes to the shell's `themeBuilder`, and the brand's colours |
| `lib/Sqlite/` | `loadSqlite3`: FFI natively, `sqlite3.wasm` over IndexedDB or in memory on the web |
| `lib/Testing/` | `loadAnthologyFonts()` for widget tests that measure real text |
| `lib/l10n/` | The en/de/fr `.arb` catalogues and the committed generated Dart. OrchestrANT's packages carry the `.arb` files: Python reads them |
| `packages/anthology_flet/` | The widgets as controls of a Flet app: OrchestrANT's window in Python ([README](packages/anthology_flet/README.md)) |
| `packages/anthology_test_support/` | Dev-only checks both apps run (layout, contrast, navigation, settings, frame times, corners) and the fakes |
| `assets/` | The shared corpus, referenced as `packages/anthology/assets/...` |
| `scripts/` | Wrappers that run the hub's Dart gate and Renovate driver |
| `test/` | Widget and localisation tests |
| `third_party/ANTfrastructure` | The hub submodule, on its `develop` branch |

Packages: `anthology`, `anthology_flet`, `anthology_test_support`.

## 2. What ANTfrastructure owns — links only

Start at [`third_party/ANTfrastructure/docs/INDEX.md`](third_party/ANTfrastructure/docs/INDEX.md): it maps
each topic to its owning page. When this file contradicts the hub, the hub wins.

| Topic | Where |
| --- | --- |
| The Dart gate and the files it formats | [code-quality-tooling.md § Dart file enumeration](third_party/ANTfrastructure/docs/code-quality-tooling.md#dart-file-enumeration) |
| The docs site: build, link gate, publishing | [docs-sites.md](third_party/ANTfrastructure/docs/docs-sites.md) |
| Renovate: the App's pull requests and the local CLI | [dependency-updates.md](third_party/ANTfrastructure/docs/dependency-updates.md) |
| What the CI image ships | [consumer-image-contract.md](third_party/ANTfrastructure/docs/consumer-image-contract.md) |

This repo runs the hub's scripts and copies none: `flutter_checks.sh` (the Dart gate), `run-lint-gates.sh`,
`renovate-local.sh` and `docs-site.sh`. A local file with such a name is a wrapper that finds and
runs it, so fix behaviour in the hub, never in the wrapper.

## 3. Critical invariant: submodule pins

- `third_party/ANTfrastructure` is a recorded gitlink from hub `develop`; `git submodule update --init`
  restores it. `lint-gates.yml` checks it.
- A change adds a file to `changelog.d/` and leaves `CHANGELOG.md` alone ([how](third_party/ANTfrastructure/docs/changelog-entries.md)).
- The workflows call the hub's reusable workflows and actions at `@develop`: push a hub change a job
  depends on first, then move the gitlink.
- OmniAccelerANT and jotrockenmitlocken pin this repository and run `anthology_test_support`'s contracts;
  a breaking change here breaks them at their next pin move.

## 4. Pitfalls specific to this project

- Keep one router for the shell's lifetime: replacing it discards drafts and stops OmniAccelerANT's webcam
  and ESP32 sessions. `AppAttributesScope` updates the routed widgets instead
  ([getting-started.md](docs/getting-started.md#application-state-and-files)).
- Reload a stateful asset widget's future in `didUpdateWidget` when its path, locale or bundle changes,
  never on a theme change alone.
- Route every file button through `lib/Media/Files/file_actions.dart`; `pickFile` is the one file-open dialog.
  Tests inject `FakeFileActions` under a `FileActionsScope`.
- Keep `flutter_test` out of the production dependencies; `anthology_test_support` owns it.
- Wire `UpdateCheck` through direct imports. The app must supply its version, release `Uri` and fetcher.
  Call `run()` on page visits, not from a timer. The fetcher owns timeout, cancellation and cleanup.
  The app persists opt-out; see [update checks](docs/getting-started.md#update-checks).
- Source `scripts/lib/antfrastructure.sh` for the hub's path; never retype its lookup. The file is a copy that
  `.antfrastructure-shared.manifest` declares. Change it in the hub.
- `lib/Theme/kataglyphis_brand.dart` is generated in DocumANTation. Never hand-edit it. Refresh `brand-dart`
  after the hub pin moves ([contract](third_party/ANTfrastructure/shared/config/README.md#dart-and-flet-brand-artifacts)).
- Never `dart format .`: the gate formats tracked files, so a new `.dart` file escapes the format check
  until it is `git add`ed
  ([hub § dart format](third_party/ANTfrastructure/docs/cpp-and-python-tooling.md#dart-format-the-tracked-files-in-the-floors-style)).
- Never pass `--strict false` to the Dart gate; `scripts/run-dart-checks.sh` takes only `--test-platform`.
- Mark a test that reads the checkout or loads an asset through `rootBundle` `@TestOn('vm')`, and a
  browser-only one `@TestOn('browser')`: the suite runs on the VM and in Chrome.
- Never rename an app's `loadSqlite3(indexedDbName:)`: a new name orphans the visitor's database.
  OmniAccelerANT passes `kataglyphis_inference_engine`; jotrockenmitlocken passes none.
- Commit the generated Dart under `lib/l10n/`: a consumer's `flutter pub get` never runs gen-l10n for a
  dependency.
- Ship a bundled third-party file's licence: declare it in `pubspec.yaml` and register it in
  `lib/Licenses/bundled_licenses.dart` (`test/bundled_licenses_test.dart`).
- Register package fonts as `packages/anthology/<family>`; a bare family name falls back silently.
- Declare an asset in `pubspec.yaml` only if one of the two apps names it; search both consumers for its
  basename before adding or deleting one.

## 5. Build, run, test

Run every check locally first, in the family image
([run it locally first](third_party/ANTfrastructure/docs/consumer-image-contract.md#run-it-locally-first)).
The wrappers find the hub at `third_party/ANTfrastructure` after `git submodule update --init`.

| Task | Command | Runs in |
| --- | --- | --- |
| Dart gate (VM) | `bash scripts/run-dart-checks.sh` | CI image |
| Dart gate (Chrome) | `bash scripts/run-dart-checks.sh --test-platform chrome` | CI image |
| Lint gates | `bash third_party/ANTfrastructure/linux/scripts/run-lint-gates.sh "$(pwd)"` | host |
| Docs site | `DOCS_BUILDER=markdown DOCS_API=dartdoc bash third_party/ANTfrastructure/linux/scripts/docs-site.sh build` | CI image |
| After editing a `lib/l10n/*.arb` | `flutter gen-l10n`; commit the generated Dart | CI image |
| What is behind | `GITHUB_COM_TOKEN="$(gh auth token)" bash scripts/linux/renovate-local.sh` | host |

- Turn on the hooks once per clone, by absolute path:
  `git config core.hooksPath "$(git rev-parse --show-toplevel)/third_party/ANTfrastructure/shared/linux/templates/git-hooks"`.
- [docs/ci.md](docs/ci.md) describes the workflows. On a push or pull request: `docs.yml`, `lint-gates.yml`,
  `code-quality-report.yml`. Nightly: `nightly.yml`. Weekly and on `main`: `codeql.yml`.
  On `main`: `release.yml`.

## 6. Docs owned by this repo

| Page | Topic |
| --- | --- |
| [README.md](README.md) | The overview, and the site's start page; `dart doc` shows it too, so its links are absolute GitHub URLs |
| [docs/getting-started.md](docs/getting-started.md) | Prerequisites, the Dart gate, application state and files, dependency upgrades |
| [docs/chat-widgets.md](docs/chat-widgets.md) | The chat and agent-run widgets |
| [docs/ci.md](docs/ci.md) | Every workflow and job |

- A new page gets a row in the README's documentation table. The row is its card and its place in the
  sidebar. [How the site is laid out](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/docs-site-structure.md).
- `docs.yml`'s `docs` job publishes the site to <https://omnifronteer.jonasheinle.de> from `nightly.yml`
  and `release.yml`, never on a pull request or a `develop` push.
- A page that restates a hub page fails `doc-dupes --against-hub`: link the hub instead.
