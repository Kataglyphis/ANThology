# Backlog

Open work for ANThology, in the format the agentic loop reads: `- [ ]` is a task, `- [b]` a blocked one
([the loop](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/windows-agentic-loop.md)). Done work
leaves this file; `CHANGELOG.md` and git keep its history.

- [b] Delete `build_silvers.dart`, `BlockEntry`, `csv_data_page.dart` and `UserSettings.fromJsonFile`. Only
  jotrockenmitlocken still uses them, until its own move to this package is on `develop`.
- [ ] Give the nested list of the contact page (`assets/documents/footer/contactDe.md`) room on a phone with text at
  twice the size: it overflows by 21 px, because a nested Markdown list enlarges its text a second time. Then add
  `/contact` to the routes that jotrockenmitlocken's layout test checks.
