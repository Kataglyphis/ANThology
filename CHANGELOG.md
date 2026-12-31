# Changelog

## [Unreleased]

### 2026-12-31 — No space after a link in Markdown

- A link in Markdown stood a space away from the comma or the full stop after it, for example a source's number in an answer.

### 2026-12-31 — On Windows a file opens from a folder with a # in its name

- `FileActions.openPath` opened nothing below a folder such as `C#`, and neither did `open` where the temporary folder has
  such a name.

### 2026-12-30 — A page's main card takes the height that is left

- `PageStage` is a page's main card in a `StageRoom`. The layout measures what the view has left below the heading and the
  notices, and the card takes it, from 200 to 760 pixels. In OmniAccelerANT a footer of two lines covered the text field.
- A long message in a low `ChatFrame` scrolls inside its field, and a long note above the field scrolls too.

### 2026-12-30 — A message field that a page can write into

- `ChatInput`, `ChatFrame` and `ChatPanel` take `extras`: a `ChatDraft` that the page keeps, a button beside Send and a line
  above the field. OmniAccelerANT puts its microphone there.
- A closed field that holds words can be changed and copied. It still sends nothing.
- `StatusNotice` takes `live`, for a notice that a screen reader says though it is no error.

### 2026-12-30 — A folder dialog, and sources under an answer

- `FileActions` has `pickFolder` for a folder's path and `openPath` for a file or folder of this computer. An app with its
  own `FileActions` needs both.
- `ModeHeader` keeps the words of four modes whole on a phone.
- `ChatBubble` takes a `footer` under its text, and `onLink` for a tapped link, such as a number that leads to its source.

### 2026-12-30 — The Flet photo stage hides the camera where there is none

- `AnthologyDetectionStage` has its camera button only when the program sets `on_camera`. OrchestrANT's phone app showed one
  that did nothing.

### 2026-12-29 — The French texts say "vous", and the chat's figures have a decimal comma

- The sentence about a list that could not be loaded said "tu". `anthology_test_support` has `registerFormalFrenchTest`,
  which finds one.
- The chat's tokens per second and the agent's seconds left have a decimal comma in German and French, as the board's
  figures do.

### 2026-12-29 — Two French sentences take a server's name

- "Les réponses viennent de le serveur …" is "C'est le serveur … qui répond." now, and "Réponse de" is "Réponse donnée
  par". The German sentence about a server that does not answer properly says what to check. No English text changed.

### 2026-12-29 — The German texts say "du"

- The contact, cookie, accessibility, copyright and privacy pages said "Sie", while the rest says "du". Only the summary of
  the CC BY licence keeps the words of Creative Commons.
- `anthology_test_support` has `registerInformalGermanTest`, so that an app can hold its own texts to it.

### 2026-12-29 — A copy button with words

- `CopyTextButton` takes `labelled`: its words stand on the button instead of in a tooltip, for a window with one thing to
  do.

### 2026-12-29 — A model's text fetches nothing, and an agent's run outlives its view

- `ChatBubble` and the agent's steps show a picture in a model's Markdown as its name and address, and a web address opens
  on a tap (`modelMarkdownGenerator`). Fetching it could carry the conversation to its server. `MarkdownPage` shows its
  pictures as before.
- Breaking: `AgentSession` has a `transcript` instead of the `events` stream, and `AgentTranscript` is a `ChangeNotifier`.
  `AgentRunView` can now close and open again: it used to fail on the stream, and lost the run. `FakeAgentSession` has no
  `events` and no `close()` any more.

### 2026-12-29 — The bars' full value has a name of its own

- `AnthologyValueBars` takes the value of a full bar as `full_at`. It was `scale`, which Flet also reads to magnify the
  whole control. No app had set it yet.
- `BoardPanel` writes its memory and temperature with a decimal comma in German and French.

### 2026-12-29 — One set of texts and four more widgets for both apps

- The texts OmniAccelerANT and OrchestrANT both show live in `lib/l10n/`, now in French too. OrchestrANT's Python reads
  the `.arb` files themselves, so a changed sentence reaches both apps.
- `ValueBars`, `DetectionFrame` with `DetectionOverlay`, `DetectionStage` and `BoardPanel` come from OmniAccelerANT. They
  take plain values and callbacks: the camera, the detector and the link to the board stay in the app.
- `className` gives a detector class its German or French name, and `StageStart` is the middle of an empty stage.
- `packages/anthology_flet` draws them as `AnthologyValueBars`, `AnthologyDetectionFrame`, `AnthologyDetectionStage` and
  `AnthologyBoardPanel`.

### 2026-12-29 — The chat, the agent and the owner for Flet

- `packages/anthology_flet` draws three more controls: `AnthologyChatPanel` (a conversation), `AnthologyAgentPanel` (an
  agent's run with Approve and Deny) and `AnthologyAboutMe` (the owner's portrait, contact and skills).
- `AboutMeColumns` is `AboutMeLayout` without its page, for an app that brings its own. `skillProjects` says which
  Kataglyphis repositories show a skill. It comes from OmniAccelerANT, so that both apps link the same ones.

### 2026-12-29 — A release is checked once

- `release.yml` with `candidate=true` runs every check on `develop` and publishes the docs site. `main` then only tags
  that commit instead of running them again ([how](docs/ci.md#workflows)).

### 2026-12-27 — The same badges as every repository

- The badges follow the hub's one set: the same names in the same order in every repository, and the rest behind
  `All workflows`. A badge turns red only for a run on the default branch.

### Added

- `packages/anthology_flet`: the package's frame, page parts, chart, notices and legal texts as controls of a Flet app. A
  Python program gets OmniAccelerANT's look from the widgets themselves.
- `LineChart`, `FigureTiles`, `TitledCard` and `ModeHeader` come from OmniAccelerANT's profiling and camera pages, so that
  both apps draw them from here. `PageRail` and `PageBar` are the shell's navigation without a router.
- `Footer` takes `onOpenPage`, and `legalCommands` and `openCommand` build palette entries, for an app without `go_router`.
  `LicenseList` is the list of the licences page on its own.

### Changed

- The flags of the lint gates stand once, in `quality-report.toml`. The push hook now runs the ratchets and the check of
  `AGENTS.md` too, as CI does.
- `csv` 9: a number that would lose digits stays text. The table's own reader does not convert, so nothing else changes.
- `kataglyphisTheme` replaces `editorialTheme`: the brand's own colours, square flat parts and large titles, as on the
  slides. A test holds the colours to the hub's `brand.css`. Another colour from the shell's menu keeps the shapes. The old
  name and import still work. `HoverCard` takes a tint under the mouse; it no longer lifts or throws a shadow. The
  package's own cards, notices, tags and tables are square under every theme.
- On a screen narrower than 600 px a page's title is 30 px high, so that "Datenschutzerklärung" stays on one line.
- A line parts the bottom navigation bar from the page.
- The generated localizations are the ones Flutter 3.50.2 writes: `localizationsDelegates` holds `material_ui`'s
  `GlobalMaterialLocalizations.delegates`. Before, `flutter pub get` on the next CI image changed the tracked file, and the
  image's acceptance refuses a consumer that changes its own sources.
- The landing page's animation is re-encoded to 635 KB (from 934 KB): same size, 151 frames and timing. It loads on a first visit.
- The navigation rail names each page under its icon on tablets and small windows, where a tooltip was the only name. A page
  that is not on the rail keeps the entry it was opened from; it used to mark the first one. In a low window the pages
  scroll and the language and theme buttons stay in reach.
- `kataglyphisTheme` shows errors on a tint of the surface instead of Material's solid red, and a `StatusNotice` carries its
  tone in the icon. The notice takes a small `detail` for the technical side of a message.
- `NavigationBars` takes `onSelected` instead of the navigation shell, so the frame opens a page in one place, once.
- On `ThemeMode.system` the light and dark button follows a system that switches while the app runs. It kept the scheme the app started in.
- `LandingPage` shows an app's posts as `BlogEntries`, the cards of jotrockenmitlocken's start page, which now come from here.
  The two scrolling columns of uneven cards are gone, and `landingPageAlignment` with them: a settings file may drop it.
- `kataglyphisTheme` sets body text and small labels without Material's wide letter spacing.
- `KataglyphisAppShell` removes the web shell's start screen itself, once it has drawn a page behind it. Apps called
  `dismissBootOverlay()` before `runApp`, which showed an empty white page in between; they drop that call.
- Escape closes the command palette without an error where it sits above the navigator, as in both apps.
- Messages in a `ChatMessageList` stand apart, and the visitor's own are in the calmer tone of the chosen buttons.
- `SettingsLoader.loadShared` loads what both apps start from: the app and blog settings, the owner's profile and one file of
  the app's own, as a typed record (`SharedSettings<T>`). It still read the old user settings file, so no app called it.
  `parseUserSettings` is gone.
- The documentation button and the palette's documentation command open the whole address. They dropped its query and fragment.
- An app's name and title are German under every German locale. Under one with a country, such as `de_AT`, they were English.

### Removed

- Six Dart files that no app reached: `DataList`, `BlockEntryList` and the stubs behind the old download and open buttons
  (`download_stub.dart`, `download_web.dart`, `open_stub.dart`, `open_web.dart`).
- The portrait of the about-me page (226 KB). Both apps show the same picture from the Kataglyphis repository.
- The private lookup of the hub (`scripts/lib/find-hub.sh`) with its test and CI job. `run-dart-checks.sh` and `renovate-local.sh`
  use the bootstrap every consumer has. `--hub` goes with it: set `ANTFRASTRUCTURE_DIR`. A clone beside the checkout is
  no longer found by itself.
- `.github/actionlint.yaml` and `.github/FUNDING.yml`. The hub's lint gate brings the runner labels, and the account's `.github`
  repository the sponsor link.

### Added

- Generic update checks from OmniAccelerANT are available here: `UpdateCheck` takes the app's version, release `Uri` and fetcher.
  `latest_release_io.dart` reads native HEAD redirects with the supplied timeout; `latest_release_stub.dart` returns null.
  Tests cover concurrent calls, cached answers, explicit retries, opt-out and fake transports.
- `AboutMeLayout` takes `links`: what stands beside the mail button, such as a button to the person's blog. Without them
  the page looks as before.
- `assets/documents/blog/shared_posts.json` describes the three posts of this package, which both apps described by hand, and
  `WorleyNoiseTextures.zip` lies beside them. An app names a post with `"shared": true` in its `blog_settings.json` and can add
  files of its own. The zip's text reads "Use it for your own projects.": the apps' entries had "you own".
- `expectSharedSettings` in `anthology_test_support` checks the settings an app ships, with every file they name.
- `TextContrastGuideline` in `anthology_test_support` measures contrast with a text's own colour, also under an opacity, a
  gradient or a filter, and `appGuidelines` uses it. Flutter's check took thin letters for grey and overlooked a weak word
  among strong ones. Large text starts at 24 px, or 19 px in bold, as WCAG counts; Flutter starts at 18 and 14.
- Small helpers that the apps wrote again: `RetriedLoad` keeps what a load gives and forgets a failed one, from OmniAccelerANT;
  `BrowserHelper.open` takes a whole `Uri`; `matchesWords` is the search by words of the palette and the tables; `isInView`
  tells whether a widget shows in its scrollable.
- `anthology_test_support` holds the frame-time run, its driver and the test for square corners, which both apps kept for
  themselves: `registerPerformanceTests`, `performanceDriver` with the median over several drives, and
  `registerSquareCornersTest`. The package now depends on `integration_test`.
- The tests of this package's classes that only jotrockenmitlocken had: the fields of posts and reviews, the page configs,
  `FileTable`, the order of the colours and a missing GitHub account.
- `CsvCollectionPage` and `CsvCollectionList` show a CSV file as a `CsvCollection` describes it: the columns' widths, what a cell
  makes of its text, the links to reviews, the first order and what stands above the table. A new collection needs no
  classes of its own.
- `registerFallbackFontLicenses()` with the OFL text of the fallback fonts, which each app kept for itself. An app that serves the
  fonts calls it.
- A Markdown page plays films: a still picture inside a link to a bundled `.mp4` or `.webm` gets a play button. On the web the film plays in the page, in the browser's own player and silent at first, and nothing
  of it loads before the press; elsewhere it opens in the system's player (`FilmPlayer`).
- `SkillTable` links skills to projects: with `projectsOf`, a skill that has some becomes a button for a small card
  (`SkillChip`, `SkillProject`) with a picture, name and description of each. The card opens under a resting mouse, on
  a tap and from the keyboard, and one click opens the project. Without `projectsOf` the table is unchanged.
- `ChatPanel(start: …)` fills an empty conversation, with a model to load or questions to try, and `closed` shuts the field
  with the reason in it: before, a message typed too early was gone without a word.
- `shared_commands.dart`: the palette commands and texts every app has (footer pages, posts, theme, languages, profiles), from
  jotrockenmitlocken. `AppSettings.paletteButton` puts a search button into the app bar.
- `AppSettings.docsUrl` puts a "Documentation" button into the app bar, the way back from an app to its docs site.
- `AboutMeLayout`: the portrait and the contact beside an app's facts, so both apps lay out their about-me page once.
- `DetailsTile`: an `ExpansionTile` that scrolls the page to what it opened. It can also start open, and open it
  is outlined like a card. `editorialTheme` drops the dark lines that Material rules around any other open tile.
- A page off the rail can say where it belongs (`SimplePageConfig('/images', railRoute: '/ai')`): the rail and the bottom bar
  mark that entry while it is open, also when it is the first page.
- `SinglePage` offers `BackToTop` on a long page, as `ContentPage` does.
- `FeaturedQuote` (`lib/Media/featured_quote.dart`): a card with one quote for the day, the same for every visitor, with buttons for another one and to copy it. `AnthologyTable` takes a `header` between its heading and search, and a `CsvDataList` builds one from its rows with `buildHeader`.
- `SkillTable` gets a search field: a group whose heading matches stays whole, otherwise only its matching skills stay, and a group without one goes.
- `AnthologyTable` gets a search field when its list is longer than one page: a row stays when every word typed appears in one of its cells, and "Nothing matches." stands in for an empty result. The quotes, books, films and games lists become searchable.
- A blog post opens with `PostMeta`: its date and reading time in one line and, in a browser, a button that copies the post's address. `readingMinutes` and `loadReadingMinutes` move here from jotrockenmitlocken, so its home page cards show the same line.
- The 404 page suggests the page a mistyped address probably meant ("Did you mean /colony?", `closestRoute`): the router passes the missed path on as `?from=`, and a page within a third of its letters, at most four, is offered first.
- Every code block on a markdown page has a copy button in its top right corner (`copyableCode`), with the tooltip "Copy the code" in German, English and French.
- `FileTile` starts with an icon for the file's type (PDF, picture or other document) in rows 480 px wide and up, so a phone or a narrow card keeps the width for the label; `fileTypeIcon` picks it.
- `FileActions.saveBytes` offers bytes made at run time for saving: a Blob download on the web, the system's save dialog elsewhere.
- The about-me table's e-mail address can be selected and has a copy button beside it, for visitors whose browser
  has no mail program behind the mailto button. `CopyTextButton` (`lib/Media/copy_text_button.dart`) shows a tick
  for two seconds and tells screen readers.
- The 404 page offers "Search the site" beside "Go to the start page" when the app has a command palette; a moved
  page is often one search away. `CommandPalette.isAvailable` tells a button whether a palette sits above it.
- `OnScreenTickers` (`lib/Widgets/Scroll/on_screen_tickers.dart`) runs its child's animations only while some of it
  shows in the enclosing scrollable. A list builds items a little beyond the screen, and an animated GIF or WebP
  there kept the page drawing frames nobody saw. The blog overview's thumbnails use it; `onChanged` tells a ticker
  above it, such as a page's own, when to stop.
- The blog overview (`BlockOverviewPage`) shows each post as a card with its picture, title and date that opens it,
  newest first or A–Z by a switch, instead of a table; on a phone the picture sits above the text.
- `BackToTop` (`lib/Widgets/Scroll/`): a small button in the corner of a long page once the reader is more than a
  screen down; it glides back to the start, or jumps under reduced motion. Hidden, it takes no focus. Every
  `ContentPage` has it. Its label is in English, German and French (`backToTop`).
- `ReadingProgress` (`lib/Widgets/Scroll/`): a thin bar along the top of a long page that fills as the reader goes
  down; only its scale changes, so the page is not repainted. `ContentPage(showProgress: true)` adds it, and
  `MarkdownContentPage` does so for every article.
- `kataglyphisTheme` (`lib/Theme/kataglyphis_theme.dart`) for `KataglyphisAppShell.themeBuilder`: the brand's colours,
  square flat surfaces with hairline outlines, large headings, 44 px buttons, slim scrollbars and fading route changes.
  `editorialTheme` is its old name.
- Motion that paints its child once and stays still under the system's reduced-motion setting
  (`lib/Widgets/Motion/`): `Reveal` and `FadeRise` fade a child in as it rises, `PageEntrance` replays that whenever a
  shell branch is shown again and keeps its state, `GrowIn` runs a value from 0 to 1 once, `HoverZoom` grows a child
  under the mouse.
- `HoverCard` (with `onTap`, one focusable button that lights up under focus as under a mouse) and `SectionHeading` in
  `lib/Decoration/`, and `SizedAssetImage` (`lib/Media/Image/`), which decodes an
  asset at the size it is drawn.

### Changed

- `analysis_options.yaml` includes the hub's shared Dart analyzer config instead of spelling the same rules out.
- The AI and rendering blog posts write their demo formulas in plain characters (∑, ±, √, ², ≤) instead of LaTeX, which showed as raw text: no math package to download.
- `SizedAssetImage` holds an animated GIF or WebP on its first frame when the system asks for reduced motion (`MediaQuery.disableAnimations`): the home cards, the blog overview and the 404 page stop moving for those visitors.
- The 404 page's picture is dimmed to 80 % in the dark theme, so its white ground no longer glares on the dark page.
- Roboto's Italic and Bold Italic faces go (144 KB): Flutter web fetches every declared face before the first frame, and the engine's slanted Roboto looks nearly the same in the few italic captions and notes.
- `AGENTS.md` sets `core.hooksPath` by absolute path, `"$(git rev-parse --show-toplevel)/…"`: the hub's lint gates warn that a relative one runs no hook in a linked worktree.
- CI runs in the family's three tiers. A pull request or a `develop` push runs the lint gates and the VM Dart gate.
  The Chrome pass, the site build and its publish move to the new `nightly.yml`, and still run on every release.
  `codeql.yml` replaces CodeQL's default setup: weekly and on a push to `main`. Pushes to other branches no longer
  run the pins and the quality report; their pull requests do.

### Fixed

- Markdown text takes the system's text size once, at every depth. At twice the size a heading stood four times as large, a
  list item eight times and a nested one 32 times, so the contact page overflowed a phone. Android's scale, which enlarges
  small text more than large, holds inside lists too, and a list's indent grows only as far as a two-digit number needs.
  Markdown pages, chat answers and an agent's steps share the fix (`anthologyMarkdownGenerator`);
  `anthologyMarkdownConfig` now requires the `textScaler`.
- `LandingPageEntry` lays out again: its file row is measured for its width, which the row's new type icon made
  impossible; `FileTile(typeIcon: false)` is the measurable row. The copy buttons take 48 px taps, as the tap-target
  guideline asks.
- The button for another quote on `FeaturedQuote` takes 48 px taps as well; it took 40.
- Light code blocks on a Markdown page sit on their highlight theme's own `#fefefe`, as the dark ones sit on `#2b2b2b`. On
  `#eff1f3` its red, brown and blue were too weak, the blue with 4.0:1.
- `registerAppLayoutTests` looks at loaded pages. A file that an earlier test had read never arrived in the next one, and the
  guidelines gave a page no time to load after its first frame, so they judged jotrockenmitlocken's blog post as a spinner.
- `BackToTop` hands its child the constraints it was given, so a page whose content is narrow no longer shrinks to it.
- The footer's "external links" heading wraps instead of overflowing a phone at large text, and `registerAppLayoutTests` now scrolls each page to its end, so the footer and everything else below the fold are laid out at every size it checks.
- `KataglyphisAppShell` builds its themes again only when the builder, seed colour or font changes. A theme with
  closures in it (as `editorialTheme` has) never equals a fresh copy of itself, so each crossing of a layout
  breakpoint made `MaterialApp` animate between two equal themes and rebuild every page on each frame of it.
- `SizedAssetImage` no longer decodes its picture again at every step of a window resize, nor blanks it meanwhile. The
  decode width is rounded up to one of a few `steps` (128 to 4096 px), and the old picture stays up until the new one
  is ready.
- Typing in the command palette works where apps put it, in `MaterialApp.builder` above the navigator. Each
  keystroke used to throw "No Overlay widget found" from the field's selection handles, so the list never
  filtered. The palette now brings its own overlay.
- A data table whose file cannot be read (`CsvDataList`) says so in a sentence on an error notice, in English, German
  or French, with the technical error under it, instead of only the raw error text.
- The wide footer's links keep their 32 px look but take 48 px taps, as the tap-target guideline asks. Its rule sits
  16 px below the page, so a text line the page cuts at the footer no longer fails the contrast guideline on the
  rule's colour.

## [3.0.0] - 2026-12-16

### Changed

- A push to `main` is a release now: `release.yml` runs the checks, publishes the docs and tags `v<version>`, by the
  [family's versioning rule](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/versioning.md). The README shows the newest release.
- Every shared page has one calm frame: `ContentPage` with its new `PageHeader`. The tables, text pages, licences,
  blog overview, SQLite check and 404 page use it. The thick mint borders are gone.
- `AnthologyTable` pages without blank rows, and on a phone it shows each row as an entry, so no column is cut off.
- The wide footer takes two lines instead of five. Links in Markdown take the theme's primary colour: their blue was
  unreadable on a dark page.
- `AboutMeTable`, `SkillTable`, `PerfectDay`, `FileTable` and `DataPageEntry` are redrawn. `PerfectDay` shows bars
  in the theme's colour. `File.label` names a file for readers.

### Removed

- `PieChartWidget` and the `fl_chart` dependency, `CenteredBoxDecoration`, `FileDownloadIcon`,
  `DownloadButton.outline`, and `lastModified`, `followLabel` and `imageCaptioning` of `DataPageEntry`.

### Added

- **One docs structure.** The hub's markdown builder makes the site (`builder: markdown`, `api: dartdoc`). The README
  is the start page, its documentation table the cards and the sidebar, and the API reference sits under `api/`. It looks and works like every
  other docs site of the family. `scripts/build-docs.sh` is gone; a guide moves from
  `guide-<name>.html` to `docs/<name>.html`.
- Three parts that grew in jotrockenmitlocken, for every app: `CommandPalette` (Ctrl+K or Cmd+K searches the app's
  commands), `ContentPage` (title, introduction, content and the phone's footer) and `parseKataglyphisProfile`
  (the owner's details from the Kataglyphis repository as `UserSettings`).
- `KataglyphisAppShell.overlayBuilder`: an app wraps every routed page with its own layer, such as a command
  palette, below the theme and localizations and with the shell's `GoRouter`.
- `KataglyphisAppShell.themeBuilder`: an app builds its own light and dark theme from the brightness, seed and
  font family; without it the seeded Material 3 themes stay (jotrockenmitlocken's sky-compass look).
- `ChatFigures.thinkingChars`: the figures line names how many characters the model spent thinking.
- `ChatEntry.thinking` and `ChatThinking`: the model's thinking, collapsed under its answer until the reader opens it
  (OmniAccelerANT, "A thinking model's reasoning can be read").

- 2026-12-07: shared status widgets (OmniAccelerANT TP-W9.4). `StatusLine` and `StatusNotice` take a
  `StatusTone` (neutral, success, warning, error) and its colours from the theme: error and neutral from the
  scheme's roles, success and warning from green and amber tonal palettes at the theme's brightness, or from a
  `StatusColors` theme extension. Every tone meets the contrast guideline in both themes; an error notice is a
  live region.
- 2026-12-06: accessibility guidelines (OmniAccelerANT TP-W9.5). `registerAppLayoutTests(guidelines: true)`
  checks every route in the light and the dark theme against the tap-target, label and contrast guidelines.
  The brightness, language, social media, GitHub and download buttons name themselves to a screen reader;
  the wide language button and the file tile's download button keep a 48 px target; footer links take
  medium weight; dark code blocks sit on a11y-dark's own #2b2b2b, not #555.
  `DownloadButton` takes `iconSize` and `outline`; `downloadFile` in en, de and fr.
- 2026-12-05: the README keeps to the family's README rule: its Renovate paragraph leaves for
  `docs/getting-started.md`, which already held it, and eight highlights merge to six.
- 2026-12-05: the docs site publishes `docs/chat-widgets.md` as a guide beside Getting started; it was
  written but on no page. `AGENTS.md` takes the family template's section 3 heading and names every
  workflow; `docs.yml` turns on the hub's `agents-drift` gate, which caught the missing guide.
  `BACKLOG.md` and `quality-report.toml` complete the family layout.
- 2026-12-01: agent run widgets (TP-W6.5): `AgentRunView` over an `AgentSession`, the tool call card
  with its Read or Acts badge and Approve / Deny, the step list with Stop, tool results and errors, the
  finish reason. `AgentEvent` is a sealed Dart class over the family's agent event shape. Strings in
  English, German and French. `anthology_test_support` adds `FakeAgentSession` and `sampleAgentTurn`.
  See `docs/chat-widgets.md`.
- 2026-12-01: `FileActions.pickFile` opens one file the user chooses and returns its name and bytes:
  `file_selector` ^1.1.0's dialog natively, the browser's file input on the web (moved here from
  OmniAccelerANT). `FileActionsScope` gives a widget tree one `FileActions`; the buttons fall back to it.
  `anthology_test_support` adds `FakeFileActions`.
- 2026-11-25: one host path for the split Material packages. `material_compatibility.dart` exports
  `anthologyLocalizationsDelegates` (ANThology's catalogue and material_ui's), `anthologyMaterialBuilder`, the
  `MaterialApp.builder` that wraps the app in material_ui's `MaterialUiCompatibilityBridge` so packages still
  on `flutter/material` (markdown_widget, fl_chart) get the app's theme and localizations, and
  `anthologyMarkdownConfig`, whose images tap through material_ui's `InkWell`: markdown_widget's own needs
  `flutter/material`'s `Material` and threw under a material_ui `Scaffold`. The shell, the Markdown page and the
  chat list use them; a host building its own `MaterialApp` passes the first two. The bridge's deprecation is
  ignored at that one call until those packages migrate.
- 2026-11-25: Material and Cupertino come from the split `material_ui` and `cupertino_ui` packages, which
  Flutter 3.50 asks for in place of `flutter/material` and `flutter/cupertino`. A host or test never passes
  gen-l10n's `localizationsDelegates`, whose Material delegates are the deprecated copy's. gen-l10n's output
  carries an `ignore_for_file: deprecated_member_use` header until it emits the new delegates itself.
- `KataglyphisAppShell.preferredLocales` are tried in order after `initialLocale`, matched by language
  code; the first supported one starts the app, and the user's later choice still wins. A web app passes
  the browser's languages, so `?lang=` comes first, then the browser, then the first supported locale.
- 2026-11-25: `KataglyphisAppShell.initialLocale` picks the starting language by its language code
  before the user touches the language menu; an unsupported one keeps the first locale. OmniAccelerANT
  passes `?lang=` from the page address.
- 2026-10-30: chat widgets for language models (LAI-F3): `ChatPanel`, `ChatMessageList` with Markdown
  answers and the speed figures, and `ChatInput`, whose Enter sends and whose button stops a running
  answer; their strings are in the English, German and French catalogues. See `docs/chat-widgets.md`.
- 2026-10-27: ship Roboto's Apache-2.0 text with its fonts and list it on the licences page;
  `KataglyphisAppShell` registers it, so every consuming app's bundle names it.
  `registerAssetLicense` lets an app add its own bundled licence texts the same way.
- 2026-10-26: require a search of local and direct-submodule Bash/PowerShell helpers before
  adding a new implementation; share behavior needed by multiple consumers upstream.
- 2026-10-26: pin the shared Bash/PowerShell reuse scanner so CI reports consumer-to-hub
  overlap candidates.
- 2026-10-26: reuse ANTfrastructure's offline Renovate Git fixture in the wrapper test while
  retaining ANThology's own hub lookup and failure cases.
- 2026-10-26: keep the copied Renovate bootstrap within strict complexity and trailing-return
  limits in CI.
- 2026-10-26: copy the shared Renovate Git mode helper so a Windows-authored WSL checkout uses
  Windows Git for hub bootstrap and restores its parent config after a failure.
- 2026-10-26: bootstrap a missing pinned ANTfrastructure checkout during a real Renovate apply;
  keep the explicit hub lookup order and leave reports and previews without cloning. CI runs an
  offline Git fixture for the custom wrapper.
- 2026-10-25: verify the Renovate wrapper and shared config in CI without applying updates.
- 2026-10-25: add shared size, complexity, duplication and submodule-pin checks to CI;
  generated local reports stay in ignored `logs/`.
- 2026-10-22: keep one router across theme, language and breakpoint changes, update pages through
  `AppAttributesScope`, and dispose the router with the shell. Bottom navigation reports its
  selection consistently with the rail. Retained Markdown, skills and CSV widgets refresh changed
  asset inputs; locale variants such as `de_AT` load German Markdown.
- 2026-10-22: `FileActions` opens and saves bundled files on native platforms instead of throwing
  from enabled buttons. Browser actions use the asset prefix in debug and release; failures show
  localized feedback. Native extraction and actual button taps have regression tests.
- 2026-10-22: `packages/anthology_test_support` supplies both apps' layout and navigation
  contracts as a dev dependency. Remove unused direct Markdown/highlighter and mock dependencies.

- 2026-10-21: `MarkdownFilePage` shows a Markdown image by the asset it names: relative to the
  file, else under `imageDirectory` by path or by name (`resolveMarkdownImage`,
  `withResolvedImages`). The `imageDirectory` it took went unused, so the AI blog's
  `../../images/aiBlog/...` and a review's bare `ScreenshotWorleyNoise.png` were fetched from
  `/images/` and `/assets/` and 404ed on jonasheinle.de. `markdown_assets_test.dart` fails a
  shipped page that names an image this package does not bundle.

- 2026-10-21: the README header shows ANThology's own logo, `images/logo.svg`: an ant in an app
  window with a phone behind it, from the family set DocumANTation's `scripts/make_repo_logos.py`
  draws. `images/logo.png`, `assets/images/logo.png` and `assets/icons/faviconNew.ico` (16 to
  256 px) are rendered from it.

- 2026-10-21: CI runs the suite in Chrome too: `docs.yml`'s `checks` job runs
  `scripts/run-dart-checks.sh --test-platform chrome` after the VM run, so the web halves of
  `lib/Boot/` and `lib/Sqlite/` are tested where they run: `boot_overlay_web_test.dart`, and the
  new `sqlite_web_test.dart`, in which the web loader, the self test and the healthcheck name
  `sqlite3.wasm` when the page serves none. `run-dart-checks.sh` takes `--test-platform
  <vm|chrome>`, its only argument. `footer_and_skills_test.dart` is `@TestOn('vm')`: its
  `setUpAll` loads Roboto through `rootBundle`, which a browser test does not serve.

- 2026-10-21: what OmniAccelerANT and jotrockenmitlocken each kept for themselves now lives here,
  so both apps use one copy:
  - `dismissBootOverlay()` (`lib/Boot/`) fades out and removes the loading overlay of the shared web
    shell (ANTfrastructure `shared/web/`). jotrockenmitlocken's JavaScript timer could remove the
    overlay before Flutter was ready.
  - `lib/Sqlite/`: `loadSqlite3`, `runSqliteHealthcheck` and `Sqlite3HealthcheckWidget`, from
    OmniAccelerANT. The IndexedDB name is a parameter, and the strings are in en/de/fr. The
    self-test runs on the same loader; its web error names where `sqlite3.wasm` is served. The
    three `sqlite_self_test_impl_*` files are gone.
  - `isGermanLocale`/`localizedValue` and `UserSettings.aboutMeFileFor`. jotrockenmitlocken
    compared the whole locale, so `de_AT` got English.
  - `defaultFooterPageConfigs()`, the seven footer pages both apps listed.
  - `RoutesCreator`: `getFooter` by default, plus `pairPagesWithConfigs`, `footerPagesWithConfigs`
    (the licence route gets `OpenSourceLicensesPage`), `blogPagesWithConfigs`,
    `mediaCriticsPagesWithConfigs` and `errorPagesWithConfigs`.
  - `BlogDependentScreenConfigurations` lists `getAllPagesConfigs()`.
  - `SettingsLoader` and the settings parsers, from jotrockenmitlocken.
  - `loadAnthologyFonts()` for layout tests; `socialNetworksWithoutIcon`.

- 2026-10-20: the imprint and privacy policy, German and English, publish the e-mail
  `contact@jonasheinle.de` as a `mailto:` link, in place of `XX` and a link to `#` (owner). The
  postal address and phone number stay placeholders by owner decision. The imprint copies in the
  two sample blog pages carry the same line.

- 2026-10-20: Dependabot is off (owner: dependency upgrades go only through Renovate as a local
  CLI, ANTfrastructure's `docs/dependency-updates.md`). `.github/dependabot.yml` (pub) is deleted
  and the repository's Dependabot security-update PRs are disabled; Dependabot alerts stay on.
  `renovate.json`, `AGENTS.md` and `docs/getting-started.md` call Renovate the only watch.

- 2026-10-19: the docs site goes through the hub's reusable `build-docs.yml`: `docs.yml`'s new
  `docs` job builds it with `scripts/build-docs.sh` (the family theme, `images/`, and
  `docs/getting-started.md` as `guide-getting-started.html`), adds the hub's `.htaccess` and 404
  page, fails on a dead internal link or anchor, and publishes only a push to `develop` or
  `main`. The Dart checks are their own `checks` job and no longer build docs. Measured in
  `:latest`: 1071 documents, 0 link findings.

- 2026-10-19: the docs link the hub where they restated it (Renovate's `--apply`, the Dart
  format scope), and the lint gates' `doc-dupes --against-hub` is on (`doc-dupes-hub.allow`).
  Corrected: dependabot watches pub, so Renovate is the only watch over the actions, not over
  everything; the hub aggregator has more than six lint gates.

- 2026-10-19: the README is a short overview in the family's shape (owner: every README links
  into `docs/` for the rest). Prerequisites, the Dart gate, the tips and the Renovate wrapper's
  commands move to `docs/getting-started.md`; contributing, licence and contact are the family
  page's. The README's links into this repo are absolute, since `dart doc` makes it the docs
  site's front page.

- 2026-10-17: the README logo, `assets/images/logo.png` and `assets/icons/faviconNew.ico` are the
  family's ant (owner: one icon in every repository).

- 2026-10-15: `AnthologyTable`, the sortable table behind the books, films, games and quotes
  lists and the blog overview, sorts the way its header arrow points. A header tap sorted with
  the direction from before the tap, so the first tap on a column put it in reverse; on a table
  sorted on load (`sortOnLoaded`) a tap on another column only flipped the load column, since
  every rebuild sorted that one again; and two cells with the same text in one row, two empty
  ones say, both took the first one's width and kind. The table now sorts a copy by the column
  and direction last chosen and never reorders the caller's list. `BlockEntryList` defaulted to
  sorting by a fourth column its three-cell entries do not have. `anthology_table_test.dart`
  covers each case, `CsvDataList`'s loading and its error, and fails 3 of 7 against the old table.

- 2026-10-14: The app no longer rebuilds itself on every resize or keyboard. `KataglyphisAppShell`
  read `MediaQuery.of`, so an open keyboard or any window size change built a new binding and
  a new `GoRouter`, which dropped every page's state: open panels closed, fetched data reloaded,
  and on a phone a text field's keyboard could close itself. It now reads `MediaQuery.sizeOf`
  and keeps its router until a layout breakpoint, the language, the brightness or the colour
  changes; `app_shell_test.dart` resizes within a breakpoint and opens a keyboard without a
  second router.

- 2026-10-13: An HTML comment in a Markdown page no longer shows. markdown_widget printed
  `<!-- Telefon: 030 18 305-0 -->` as text on the Impressum in both languages and on the
  two blog pages that repeat it, the number its author had commented out.
  `MarkdownFilePage` strips comments before rendering, except inside fenced code, and
  `markdown_assets_test.dart` fails any shipped page that would still show one, an
  unclosed comment included.

- 2026-10-13: Roboto's Medium Italic face goes, 92 kB of every cold load of both
  consumers (Flutter web fetches every declared face before the first frame). Nothing
  sets italic in code, and no Markdown file puts emphasis in a heading, the only place
  weight 500 meets italic; body emphasis keeps Italic, `**_bold italic_**` keeps
  BoldItalic. OmniAccelerANT's Impressum, which has both, is pixel-identical before and
  after at 1280 and 360 px.

- 2026-10-13: `CacheHeight` and its `RenderCacheHeight` go, 61 lines in two files: no file
  here, in OmniAccelerANT or in jotrockenmitlocken imported them.

- 2026-10-12: 7.6 MB less in every build of both consumers. The 404 page's animation is
  `error404.webp`: the GIF's 100 frames at 40 ms and 800x600, the size the page shows it
  at, 0.85 MB instead of 4.9 MB (WebP quality 80; mean difference under 1 of 255 per
  channel, and none to see side by side). `funny_programmer.gif` (3.6 MB) goes, as
  jotrockenmitlocken shows the WebP since its ff3978c too. `ErrorPageWidget.imageAsset`
  names the file, and a test decodes all 100 frames from it.

- 2026-10-12: A landing page with an image downloads about 4 MB less. Measured on
  OmniAccelerANT's landing page in headless Chrome as a phone, which moved 9.1 MB cold:
  - `OpenableImage` faded every image in from `Summy&Thundy_compressed.png`, a 766 kB
    photo fetched only to be replaced. It fades in from a 1x1 transparent pixel now;
    `placeholderImage` still takes an asset. The photo stays, as OmniAccelerANT's cat cam
    test finds cats in it.
  - Roboto's Thin, Light and Black faces and their italics go, six files: Material 3
    renders weights 400 and 500, code here and in both consumers names only
    `FontWeight.bold`, and Flutter web fetches every declared face before the first frame.
  - `funny_programmer.webp` is `funny_programmer.gif` at 320 px, 151 frames at 100 ms as
    before: 0.96 MB instead of 3.6 MB, and side by side at the card's size no difference
    shows; the downscale smooths the GIF's dither, which is most of its size.
    OmniAccelerANT shows the WebP; the GIF stays for jotrockenmitlocken until it switches.

- 2026-10-12: Both consumers lay out at 200 % system font, Android's largest. A landing
  page entry's "last changed" line was a `Row` and overflowed a phone by 81 px; it is an
  `Align` now, so the date wraps. The desktop footer's three sections overflowed a 1280 px
  window by 34 px; the row sits in a `FittedBox` that only scales down, because stacking
  the sections as on a phone would make the pinned footer fill the window. At 100 % both
  are pixel-identical to before. The footer test adds 1280 px at 200 %, which fails
  without the `FittedBox`.

- 2026-10-12: Three widgets no consumer uses are gone: `ComponentDecoration`,
  `ScrollableList` and `CopyButton`, with `CopyButton`'s `copyLabel` string in all three
  locales. All three date from the first commit (May 2024); neither OmniAccelerANT nor
  jotrockenmitlocken, nor anything else here, names them. `ComponentGroupDecoration` and
  `FirstComponentList` stay.

- 2026-10-12: The privacy policy and the accessibility statement render as written. A tab
  after a list number (`1. ⇥Title`) puts the text five columns in, which Markdown makes an
  indented code block. Thirteen lines showed as grey code boxes: five titles in the German
  privacy policy, all seven rights in the English one, and the English accessibility
  statement's requirement. The first of seven bullets sat a level above the rest, and
  `markdown_widget` ran a list item's paragraphs together ("ausgeschlossen.Die
  IP-Adresse"). The numbered sections of both privacy policies are `### N. Title` headings
  with plain paragraphs now, with no tab left in the footer pages; every word is unchanged
  except six English rights titles that now start with a capital.
  `test/markdown_assets_test.dart` parses every shipped page and fails on a code block
  without a language, which only indentation produces.

- 2026-10-12: The footer and the landing page lay out at every size the consumers test.
  - A phone with its system font at 150 % overflowed by 77 px in the footer's link rows
    and by 91 px in a landing-page entry's repo line. `AdaptiveGrid` wraps each row in
    an `Align` around a `Wrap`, which keeps the `Row`'s placement in bounded and unbounded
    widths alike, and the repo line is a `Wrap`. At 100 % both are pixel-identical to
    before, on a phone and on a desktop.
  - The desktop footer takes its content's height instead of a fixed 150 px, which cut off
    a fourth row of links, and its liability text is a plain centred `Text`: in a
    `Flexible` inside the desktop footer's unbounded `Row` it never laid out.
  - `test/footer_and_skills_test.dart` pumps the footer at 1280 px, at 360 px and at
    360 px with 150 % text, with the real Roboto and seven links.

- 2026-10-12: Three frontend fixes both consumers get with their next pin.
  - The footer showed GitHub and no other social icon. Flutter's icon tree shaking keeps
    only the glyphs it finds in constants, and `socialMediaIcons` was a `final` map, so a
    web build's Font Awesome brands subset held GitHub alone, which
    `landing_page_entry.dart` names directly. The map is `const` now, and a test fails if
    it stops being one.
  - `SkillTable` stacks each title above its list at 450 px and narrower, where two equal
    columns broke "Programmiersprachen" mid-word.
  - The footer's liability text is centred and wraps, and the copyright reads
    2024–<this year> through a `{years}` placeholder (`copyrightYears`).
- 2026-10-12: Montserrat is gone, 18 declared faces and 4.3 MB of files. No code
  here or in either consumer ever named `packages/anthology/Montserrat`, yet
  Flutter web downloads every font a manifest declares before the first frame, so
  each consumer's web build fetched about 1.6 MB of it on every cold load.
  jotrockenmitlocken's `web/css/cookie.css` asks for `"Montserrat"`, but CSS never
  saw these files: no `@font-face` names them, and Flutter's renderers load
  manifest fonts into their own font collection, not `document.fonts`. Roboto, the
  theme font, stays complete.
- 2026-09-25: `docs.yml` checks the hub out at `ref: develop` and calls its
  actions at `@develop`; hub `main` is a release branch that lags it. README.md
  and AGENTS.md follow, and link the hub's docs at `develop`. Three stale claims
  in them are corrected: `renovate-local.sh --apply` does rewrite
  `pubspec.yaml`, the Dart gate also checks pubspec structure, and the README
  no longer suggests `flutter build linux` in a package that has no runner.
- 2026-09-24: `.github/workflows/dart.yml` is `docs.yml`, display name
  "Docs · deploy" — the family's workflow naming convention (owner decision:
  kebab-case files, shared lanes named alike in every repo, `<Area> · <what>`).
  Triggers, jobs and job ids are unchanged; the README badge follows the file.
- The doc-link gate's five findings over this tree are fixed, not frozen — it
  has no freeze file. `aiBlogPageEn.md` named `ScreenshotWorleyNoise.png` beside
  itself, where no copy has ever existed; it now points at
  `assets/images/aiBlog/`, the copy 2.0.0 kept. The other four named hub pages
  (`docs/ftp-deploys.md`, `docs/consumer-image-contract.md`,
  `docs/dependency-updates.md` twice) as if they were this repo's, which has no
  `docs/` tree and no hub submodule to resolve them against; they are hub URLs
  now.

## [2.0.0]

- **Breaking.** The data table is named after the package rather than after one
  of its two consumers: `JotrockenmitlockenTable`, `JotrockenmitlockenTableState`
  and `JotrockenmitlockenTableInfoProvider` are now `AnthologyTable`,
  `AnthologyTableState` and `AnthologyTableInfoProvider`, in
  `lib/Media/DataTable/anthology_table{,_info_provider}.dart`.
- **Breaking for anything that loaded them by path.** The unreferenced
  personal-site assets are gone: four of the five `Bewerbungsbilder` portraits,
  `assets/images/Pages/Blog/` (the OpenGLRenderer and VulkanRenderer
  screenshots), `assets/videos/`, two cat images, the PayPal QR code and the
  barbell icon and image. Every one was in both app bundles and named by
  neither. `pubspec.yaml` declares the one portrait that IS used instead of its
  directory.
- `scripts/run-dart-checks.sh`: the Dart gate as one command, so the check that
  blocks the deploy can be run locally. `scripts/renovate-local.sh` moved to
  `scripts/linux/renovate-local.sh`, and both wrappers now share the hub lookup
  in `scripts/lib/find-hub.sh`.
- The lint gates moved into `dart.yml` as a `lint` job the deploy `needs:`, run
  `--ratchets`, and both jobs now also run on pull requests. `lint-gates.yml` is
  gone; the deploy step is `push`-only.

## [1.1.0]

- l10n: the package ships its own English, German and French catalogues
  (`lib/l10n`, generated Dart committed; `flutter gen-l10n` after editing an
  `.arb`). The `String Function(BuildContext)` closures the apps used to pass in
  are gone.
- The shared asset corpus both apps load: the assets, fonts and legal texts that
  OmniAccelerANT and jotrockenmitlocken carried as byte-identical copies now
  live here, referenced as `packages/anthology/...`; fonts are declared under
  `flutter:` and register as `packages/anthology/<family>`.
- ContainerHub renamed to ANTfrastructure everywhere the hub is named.
- `scripts/renovate-local.sh`: the family's Renovate CLI, reachable without a
  hub submodule — the wrapper finds an ANTfrastructure checkout instead of
  assuming one.
