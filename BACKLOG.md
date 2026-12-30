# Backlog

Open work for ANThology, in the format the agentic loop reads: `- [ ]` is a task, `- [b]` a blocked one
([the loop](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/windows-agentic-loop.md)). Done work
leaves this file; `CHANGELOG.md` and git keep its history.

- [b] Delete `build_silvers.dart`, `BlockEntry`, `csv_data_page.dart` and `UserSettings.fromJsonFile`. Only
  jotrockenmitlocken still uses them, until its own move to this package is on `develop`.
- [ ] Add `/contact` to the routes that jotrockenmitlocken's layout test checks, in the commit that moves its pin of this
  package past the Markdown text size fix.
- [ ] Let the cards of a Flet page take the height that is left. `AnthologyChatPanel`, `AnthologyAgentPanel` and
  `AnthologyStageCard` still take `pageStageHeight`, a guess: under a notice, or above a French footer of two lines, the
  text field is covered. `PageStage` and `StageRoom` measure it. Look at OrchestrANT's window afterwards.
- [ ] Ship the licence text of the Font Awesome fonts. `font_awesome_flutter` bundles them, but its `LICENSE` holds only the
  MIT text of its Dart code, so no app's licences page names the SIL Open Font License of the fonts. Add the text under
  `assets/licenses/` and register it in `lib/Licenses/bundled_licenses.dart`.
