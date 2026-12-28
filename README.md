<div align="center">
  <a href="https://jonasheinle.de">
    <img src="https://raw.githubusercontent.com/Kataglyphis/ANThology/develop/images/logo.svg" alt="An ant inside an app window" width="200" />
  </a>

  <h1>ANThology</h1>

  <h4>Shared Flutter/Dart UI package for the family's cross-platform apps.</h4>
</div>

<!-- readme-badges:start -->
<table align="center">
<tr><td align="right"><b>Build</b></td><td><a href="https://github.com/Kataglyphis/ANThology/actions/workflows/nightly.yml"><img alt="Nightly" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/ANThology/nightly.yml?branch=develop&amp;label=Nightly&amp;style=flat-square"></a> <a href="https://github.com/Kataglyphis/ANThology/actions/workflows/docs.yml"><img alt="Docs" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/ANThology/docs.yml?branch=develop&amp;event=push&amp;label=Docs&amp;style=flat-square"></a> <a href="https://github.com/Kataglyphis/ANThology/actions"><img alt="All workflows" src="https://img.shields.io/badge/All%20workflows-lightgrey?style=flat-square"></a></td></tr>
<tr><td align="right"><b>Release</b></td><td><a href="https://github.com/Kataglyphis/ANThology/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/Kataglyphis/ANThology?label=Latest%20release&amp;style=flat-square"></a> <a href="https://github.com/Kataglyphis/ANThology/actions/workflows/release.yml"><img alt="Release" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/ANThology/release.yml?branch=main&amp;event=push&amp;label=Release&amp;style=flat-square"></a></td></tr>
<tr><td align="right"><b>Quality</b></td><td><a href="https://github.com/Kataglyphis/ANThology/actions/workflows/lint-gates.yml"><img alt="Lint gates" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/ANThology/lint-gates.yml?branch=develop&amp;event=push&amp;label=Lint%20gates&amp;style=flat-square"></a> <a href="https://github.com/Kataglyphis/ANThology/actions/workflows/code-quality-report.yml"><img alt="Code quality" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/ANThology/code-quality-report.yml?branch=develop&amp;event=push&amp;label=Code%20quality&amp;style=flat-square"></a> <a href="https://github.com/Kataglyphis/ANThology/actions/workflows/submodule-pins.yml"><img alt="Submodule pins" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/ANThology/submodule-pins.yml?branch=develop&amp;event=push&amp;label=Submodule%20pins&amp;style=flat-square"></a></td></tr>
<tr><td align="right"><b>Security</b></td><td><a href="https://github.com/Kataglyphis/ANThology/actions/workflows/codeql.yml"><img alt="CodeQL" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/ANThology/codeql.yml?branch=develop&amp;label=CodeQL&amp;style=flat-square"></a> <a href="https://github.com/Kataglyphis/ANThology/actions/workflows/renovate-entrypoint.yml"><img alt="Renovate" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/ANThology/renovate-entrypoint.yml?branch=develop&amp;event=push&amp;label=Renovate&amp;style=flat-square"></a></td></tr>
<tr><td align="right"><b>Community</b></td><td><a href="https://github.com/Kataglyphis/ANThology"><img alt="Top language" src="https://img.shields.io/github/languages/top/Kataglyphis/ANThology?style=flat-square"></a> <a href="https://www.youtube.com/channel/UC3LZiH4sZzzaVBCUV8knYeg"><img alt="YouTube" src="https://img.shields.io/badge/YouTube-Kataglyphis-FF0000?logo=youtube&amp;logoColor=white&amp;style=flat-square"></a> <a href="https://twitter.com/Cataglyphis_"><img alt="X" src="https://img.shields.io/badge/X-@Cataglyphis__-000000?logo=x&amp;logoColor=white&amp;style=flat-square"></a> <a href="https://www.paypal.com/donate/?hosted_button_id=BX9AVVES2P9LN"><img alt="Donate" src="https://img.shields.io/badge/Donate-PayPal-00457C?logo=paypal&amp;logoColor=white&amp;style=flat-square"></a></td></tr>
</table>
<!-- readme-badges:end -->

[**Docs site**](https://omnifronteer.jonasheinle.de/)

The family's shared Flutter/Dart UI package. It holds page shells, routing, layout, decoration and
media widgets, the localization catalogues and the assets the apps load.
[jotrockenmitlocken](https://github.com/Kataglyphis/jotrockenmitlocken/) (the website
[jonasheinle.de](https://jonasheinle.de)) and [OmniAccelerANT](https://github.com/Kataglyphis/OmniAccelerANT/)
build on it. Targets: Linux, Windows, web, Android, iOS.

## Highlights

- **Layout and state:** cross-platform page layout; theme, locale and layout changes preserve routes and page state.
- **Media and rendering:** downloads, dialogs, images, Markdown and tables.
- **Updates:** generic release checks and app-owned opt-out.
- **Chat:** Markdown answers, an input, the speed figures, and agent tool calls to approve or deny.
- **UI elements:** widget decoration, social media icons, email handling.
- **Localization:** English, German and French catalogues (`lib/l10n`; `flutter gen-l10n`).

## Quick start

```bash
git clone --branch develop https://github.com/Kataglyphis/ANThology.git
cd ANThology
flutter pub get && flutter test
```

A package has no platform runner: build one of the apps that use it. Prerequisites, the Dart
gate and upgrades: [docs/getting-started.md](https://github.com/Kataglyphis/ANThology/blob/develop/docs/getting-started.md).

## Documentation

| Topic | Read |
| --- | --- |
| The API | [omnifronteer.jonasheinle.de](https://omnifronteer.jonasheinle.de/) |
| Prerequisites, the Dart gate, tips, upgrades | [getting-started.md](https://github.com/Kataglyphis/ANThology/blob/develop/docs/getting-started.md) |
| Chat widgets for language models | [docs/chat-widgets.md](https://github.com/Kataglyphis/ANThology/blob/develop/docs/chat-widgets.md) |
| Continuous integration | [docs/ci.md](https://github.com/Kataglyphis/ANThology/blob/develop/docs/ci.md) |
| Quality reports, submodule pin checks | [quality tooling](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/code-quality-tooling.md) |
| Rules and commands for agents and contributors | [AGENTS.md](https://github.com/Kataglyphis/ANThology/blob/develop/AGENTS.md) |
| Known work | [BACKLOG.md](https://github.com/Kataglyphis/ANThology/blob/develop/BACKLOG.md) |
| Changes | [CHANGELOG.md](https://github.com/Kataglyphis/ANThology/blob/develop/CHANGELOG.md) |

## Contributing and contact

ANThology is one of the [Kataglyphis repositories](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/repository-family.md),
which share one way to contribute and one contact. Licence: MIT, see [LICENSE](https://github.com/Kataglyphis/ANThology/blob/develop/LICENSE).
