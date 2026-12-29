# ANThology for Flet

ANThology's own widgets as controls of a [Flet](https://flet.dev) app, so a Python program looks like OmniAccelerANT.
The Flutter code draws; Python says what to show and hears what the visitor chose.

A Flet client has to be built with this package. Add it to the `pubspec.yaml` of Flet's `client/` by its `path:`, and to
the extensions in its `lib/main.dart`:

```dart
import 'package:anthology_flet/anthology_flet.dart' as anthology_flet;

final List<FletExtension> extensions = <FletExtension>[
  anthology_flet.Extension(),
];
```

| Control | What it draws |
| --- | --- |
| `AnthologyShell` | The frame: name, search (`Ctrl K`), documentation, rail or bottom bar, language, brightness and footer, in the brand's theme |
| `AnthologyPageColumn` | The centred column of a page |
| `AnthologyModeHeader` | A page's heading with the switch between its modes |
| `AnthologyStageCard` | The card of a picture, with a status line below it |
| `AnthologyDetailsTile`, `AnthologyTitledCard` | A tile that opens, and a card with a heading |
| `AnthologyFigureTiles`, `AnthologyLineChart` | Figures as tiles, and lines over time |
| `AnthologyValueBars` | Named values as bars, or steps that follow each other in time |
| `AnthologyDetectionFrame` | A live picture with the detector's boxes over it |
| `AnthologyDetectionStage` | The photo page: hand a picture over, then see its boxes and what was found |
| `AnthologyBoardPanel` | The ESP32-S3 board: its port, what it reports, its LED and a ping |
| `AnthologyStatusLine`, `AnthologyStatusNotice` | What just happened, as a line or as a notice |
| `AnthologyChatPanel` | A conversation with a language model and the field for the next message |
| `AnthologyAgentPanel` | An agent's run: its steps, its tool calls with Approve and Deny, and how it ended |
| `AnthologyAboutMe` | The owner's portrait, contact and skills, from the files of the profile repository |
| `AnthologyLegalText` | The shared legal texts and the open source licences, by route |

Only what stands inside `AnthologyShell` takes the theme, so another Flet app on the same client keeps its own look.
Python leaves out a property that has its default value: a default here and the one in Python must be the same.

`test/anthology_flet_test.dart` of the repository tests every control the way Flet builds it.
