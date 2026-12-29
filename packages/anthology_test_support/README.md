# ANThology test support

Shared widget contracts for ANThology consumers. Add this package as a dev dependency with
`path: third_party/ANThology/packages/anthology_test_support`; the production UI package does
not depend on `flutter_test`.

```dart
@TestOn('vm')
library;

import 'package:anthology_test_support/app_contracts.dart';
import 'package:flutter_test/flutter_test.dart' show TestOn;
import 'package:my_app/main.dart';

void main() {
  registerAppLayoutTests(app: () => const App(), routes: ['/home', '/settings']);
  registerAppNavigationContract(
    app: () => const App(),
    navigationIndex: 1,
    route: '/settings',
  );
}
```

Layout checks cover the supplied routes at phone, tablet and desktop sizes, including enlarged
text. A page loads its files and pictures first. With `guidelines: true`, each route also meets
`appGuidelines` in both themes: tap targets, labels and contrast. They judge the first screen.
Navigation checks tap the bottom bar and appearance controls and verify that the router
and selected route survive language, theme and breakpoint changes. Run these contracts on the
VM: they load the consumer's real bundled assets and ANThology's fonts.

`TextContrastGuideline` of `text_contrast.dart` holds every text on screen to WCAG 1.4.3. It measures the
colour a text really has, also under an opacity or a gradient. Flutter's `textContrastGuideline` takes thin
letters for grey. It also overlooks a weak word among strong ones. On a picture, nine tenths of a text need the
contrast. Disabled controls, icons and painted text are not judged. Call `tester.ensureSemantics()` first,
as for Flutter's guidelines. It tells the check what is behind a dialog.

`registerInformalGermanTest` of `german_address.dart` finds a "Sie" in German texts that say "du".
`registerFormalFrenchTest` of `french_address.dart` finds a "tu" in French texts that say "vous".

`expectSharedSettings` of `settings_contract.dart` checks the settings an app ships. Each language needs its
translations, and each page its own route. The files of every post and of the owner's profile must be bundled.

`registerPerformanceTests` of `performance_contract.dart` is the frame-time run: the start, three rounds over the
app's tabs, and resizes. An app calls it in `integration_test/performance_test.dart` and `performanceDriver()` in
`test_driver/perf_driver.dart`. `flutter drive --profile` then writes `out/perf/frontend.json`. For the median of
several drives, pass each the same `runs` folder.

`registerSquareCornersTest` of `square_corners.dart` finds the parts of an app's `lib/` that round their own corners.

`FakeFileActions` answers `FileActions.pickFile` with a given file and records every call; wrap an
app in `FileActionsScope(actions: fake, child: ...)` where a native dialog cannot be driven.

`fake_agent_session.dart` holds `FakeAgentSession`, an `AgentSession` with no model. A test emits
the events and reads back `approved`, `denied` and `stops`. `afterApprove` and `afterDeny` emit
the loop's answer. `sampleAgentTurn()` is a step with a read call answered and an act call waiting.
