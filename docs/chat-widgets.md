# Chat widgets

`lib/Widgets/Chat/` shows a conversation with a language model and takes the next message. The
widgets hold no backend: the caller owns the messages and streams the answer into them, for example
from OxidANT's `text_generate` through OmniAccelerANT's AI Playground. Import
`package:anthology/Widgets/Chat/chat_panel.dart`, which also exports the parts.

| Widget | What it does |
| --- | --- |
| `ChatPanel(messages, onSend, onStop, busy, start, closed)` | The list above the input. `start` shows until the first message. `closed` says why nobody can answer yet |
| `ChatFrame(child, onSend, onStop, busy, closed)` | The input with any `child` above it, such as an agent's run |
| `ChatStart(child)` | `child` in the middle of the frame. `ChatPanel` puts its `start` in one |
| `ChatMessageList(messages)` | The user's messages on the right as plain text, every other role on the left as Markdown; `system` messages are not shown. It follows the end while an answer grows |
| `ChatInput(onSend, onStop, busy, closed)` | Enter sends the trimmed text, Shift+Enter breaks the line, an empty field sends nothing. While `busy` the button stops the answer and Enter sends nothing. With `closed` the field is shut and shows the reason |
| `ChatFiguresLine(figures)` | The token count, the time to the first token and the decode rate under a finished answer, and whether it was stopped or cut off at its token limit |

`ChatEntry` is one message: its `ChatRole` (`system`, `user`, `assistant`, `tool`, the roles of the
family's text contract), its text, `streaming` while it still grows, and its `ChatFigures` once it
is done. `copyWith` appends a piece or finishes it. The strings come from the `chat*` entries of the
`lib/l10n` catalogues, in English, German and French.

A picture in a model's text is never fetched, in the chat or in an agent's step: its name and address stand there, and
a web address opens on a tap (`modelMarkdownGenerator`).

`test/chat_widgets_test.dart` covers the Markdown rendering, the pictures, the streaming state, the figures in
two locales, sending by button and by Enter, the busy state and following the end. It also covers
the start and the closed field.

## Agent runs

`agent_run_view.dart` shows one run of an agent loop. `AgentRunView(session)` shows an
`AgentSession`: its `transcript`, and `approve`, `deny` and `stop` back to the loop. The session keeps the
transcript, so a view can close and open again without losing the run. The app maps its bridge onto that
interface; ANThology does not depend on the bridge. In a `ChatFrame` the field has the Stop button already,
so set `stopInList: false`.

`AgentEvent` is a sealed class over the family's event shape: `AgentPiece`, `AgentToolCall`,
`AgentApprovalNeeded`, `AgentToolResult`, `AgentStep`, `AgentDone` and `AgentFailed`.
`AgentEvent.fromJson` reads its JSON form. `AgentTranscript` folds the events into steps and calls, and tells its listeners.

| Widget | What it does |
| --- | --- |
| `AgentStepList(transcript)` | The steps, each with its budget left. A Stop button shows while the run lasts; the finish reason or the error shows after |
| `AgentToolCallCard(call)` | The tool name, a Read or Acts badge and the indented arguments. Approve and Deny show while the loop waits; then the result or the error |
| `AgentToolResultView`, `AgentToolErrorLine` | What a tool returned, and why it failed |
| `AgentFinishLine`, `AgentFailureLine` | Why the run ended |

Read tools run freely; an act call waits for Approve. A call still waiting when the run ends counts
as denied. `step.index` counts from zero; the heading shows it from one.

`test/agent_widgets_test.dart` covers the JSON shape, a view that closes and opens again, approve, deny, stop, a failed tool, a failed
run and the German strings. `anthology_test_support`'s `FakeAgentSession` drives it.

## In a Flet app

`packages/anthology_flet` draws both for a Python program. `AnthologyChatPanel` takes `messages`, each with its `role`
and `text`, and says `send` and `stop`. `AnthologyAgentPanel` takes `events`, each one event's JSON form as text. It
hands the view only the new ones, so Python appends to the list and never changes an event it told. A higher `run`
starts another run. It says `send`, `stop`, `approve` and `deny`, the last two with the call's id.
