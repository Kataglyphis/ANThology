// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'anthology_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AnthologyLocalizationsEn extends AnthologyLocalizations {
  AnthologyLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get fileActionFailed => 'Could not open or save this file.';

  @override
  String get brightness => 'Brightness';

  @override
  String get toogleBrightness => 'Toggle brightness';

  @override
  String get switchLang => 'Language';

  @override
  String get toogleLanguage => 'Toggle language';

  @override
  String get documentation => 'Documentation';

  @override
  String get selectSeedColor => 'Select a seed color';

  @override
  String get imprint => 'Imprint';

  @override
  String get contact => 'Contact';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get cookieStatement => 'Cookie statement';

  @override
  String get declarationOnAccessibility => 'Declaration on accessibility';

  @override
  String get copyrightFooterTitle => 'Copyright';

  @override
  String get externalLinks => 'External links';

  @override
  String get lastModified => 'Last modified';

  @override
  String readingTime(int minutes) {
    return '$minutes min read';
  }

  @override
  String get copyLink => 'Copy the link to this page';

  @override
  String get openSourceLicenses => 'Open source licenses';

  @override
  String get openSourceLicensesDescription =>
      'This page lists third-party packages and their license texts used in this app.';

  @override
  String get openSourceLicensesError =>
      'The open source licenses could not be loaded.';

  @override
  String get openSourceLicensesEmpty =>
      'No open source licenses are currently available.';

  @override
  String get openLabel => 'Open';

  @override
  String get sqliteSelfTestTitle => 'SQLite self test';

  @override
  String get sqliteSelfTestDescription =>
      'Runs a minimal query and shows the result.';

  @override
  String get sqliteSelfTestRunLabel => 'Run test';

  @override
  String get sqliteSelfTestRunningLabel => 'Running…';

  @override
  String get sqliteSelfTestErrorPrefix => 'ERROR: ';

  @override
  String get rerunSqliteHealthcheck => 'Re-run SQLite Healthcheck';

  @override
  String get sqliteError => 'SQLite Error';

  @override
  String get sqliteWebHint =>
      'Note: on the web, sqlite3.wasm must be served beside the page (the build copies web/sqlite3.wasm there).';

  @override
  String get myPerfectDay => 'My perfect Day';

  @override
  String get sleep => 'Sleep';

  @override
  String get studying => 'Studying';

  @override
  String get sports => 'Sports';

  @override
  String get meditation => 'Meditation';

  @override
  String get guitar => 'Guitar';

  @override
  String get familyFriends => 'Family and friends';

  @override
  String get shortDescriptionTextMyPersona =>
      'Interested in many things. I love breathing life into artificial neurons.';

  @override
  String get mailMe => 'Mail Me';

  @override
  String get copyEmail => 'Copy the address';

  @override
  String get copyCode => 'Copy the code';

  @override
  String get copied => 'Copied';

  @override
  String get spendCoffe => 'You can get me some coffee';

  @override
  String get blockEntryOverview => 'Overview of all my blog posts';

  @override
  String get blockEntryOverviewDescription =>
      'Does not include reviews of books/movies/games';

  @override
  String get entryRedirectText => 'Read more';

  @override
  String get blogEntriesOverviewLink => 'Overview of all posts';

  @override
  String get visitBlogEntry => 'Read the post';

  @override
  String get blogEntriesHeading => 'From the blog';

  @override
  String get sourceCode => 'Source code';

  @override
  String copyright(String years) {
    return 'Copyright © $years Jonas Heinle. \nAll rights reserved.';
  }

  @override
  String get disclaimer =>
      'Disclaimer: I accept no liability for the content of external links.';

  @override
  String get chatInputHint => 'Message';

  @override
  String get chatSend => 'Send';

  @override
  String get chatStop => 'Stop';

  @override
  String chatFigures(int tokens, String ttft, String rate) {
    return '$tokens tokens · $ttft ms to the first · $rate tokens/s';
  }

  @override
  String get chatStopped => 'Stopped';

  @override
  String get chatTruncated => 'Cut off at the token limit';

  @override
  String get agentToolRead => 'Read';

  @override
  String get agentToolActs => 'Acts';

  @override
  String get agentArguments => 'Arguments';

  @override
  String get agentResult => 'Result';

  @override
  String get agentApprove => 'Approve';

  @override
  String get agentDeny => 'Deny';

  @override
  String get agentAwaitingApproval => 'Waiting for approval';

  @override
  String get agentRunning => 'Running';

  @override
  String get agentDenied => 'Denied';

  @override
  String agentToolFailed(String name, String error) {
    return '$name failed: $error';
  }

  @override
  String agentStep(int number) {
    return 'Step $number';
  }

  @override
  String agentBudgetLeft(int steps, int tokens, String seconds) {
    return '$steps steps, $tokens tokens, $seconds s left';
  }

  @override
  String get agentFinished => 'Finished';

  @override
  String get agentFinishedBudget => 'Stopped at the step, token or time budget';

  @override
  String agentFailed(String kind, String message) {
    return 'The agent failed ($kind): $message';
  }

  @override
  String get downloadFile => 'Download';

  @override
  String chatThinking(int chars) {
    return '$chars characters of thinking';
  }

  @override
  String get chatThinkingShow => 'The model\'s thinking';

  @override
  String get pageNotFound => 'This page does not exist';

  @override
  String get pageNotFoundHint =>
      'The link may be out of date, or the address has a typo.';

  @override
  String get toStartPage => 'Go to the start page';

  @override
  String get searchSite => 'Search the site';

  @override
  String get searchList => 'Search the list';

  @override
  String get searchNothing => 'Nothing matches.';

  @override
  String skillProjectsWith(String skill) {
    return 'Projects with $skill';
  }

  @override
  String skillProjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projects',
      one: '1 project',
    );
    return '$_temp0';
  }

  @override
  String get searchSkills => 'Search the skills';

  @override
  String get quoteOfTheDay => 'Quote of the day';

  @override
  String get anotherQuote => 'Another quote';

  @override
  String get copyQuote => 'Copy the quote';

  @override
  String didYouMean(String route) {
    return 'Did you mean $route?';
  }

  @override
  String get columnTitle => 'Title';

  @override
  String get columnDate => 'Date';

  @override
  String get columnArticle => 'Article';

  @override
  String hoursShort(int hours) {
    return '$hours h';
  }

  @override
  String get chartPeak => 'Highest value';

  @override
  String chartAt(String time) {
    return 'At $time';
  }

  @override
  String get backToTop => 'Back to top';

  @override
  String get dataListLoadError =>
      'This list could not be loaded. Please try again later.';

  @override
  String get sortNewest => 'Newest first';

  @override
  String get sortByTitle => 'A–Z';

  @override
  String get paletteHint => 'Go to a page or open a profile';

  @override
  String paletteNoMatch(String query) {
    return 'Nothing matches “$query”.';
  }

  @override
  String paletteOpenProfile(String name) {
    return 'Open $name';
  }

  @override
  String get paletteLightMode => 'Switch to light mode';

  @override
  String get paletteDarkMode => 'Switch to dark mode';

  @override
  String get paletteLanguage => 'Language';

  @override
  String playFilm(String title) {
    return 'Play film: $title';
  }

  @override
  String get aboutme => 'About me';

  @override
  String get aboutMeBlog => 'Read my blog';

  @override
  String get imageDetectionFileType => 'Images';

  @override
  String imageDetectionFailed(String message) {
    return 'Detection failed: $message';
  }

  @override
  String get imageDetectionPick => 'Pick an image';

  @override
  String get imageDetectionExample => 'Try an example';

  @override
  String get imageDetectionDetecting => 'Detecting…';

  @override
  String imageDetectionNothing(double threshold) {
    return 'Nothing found at $threshold or more.';
  }

  @override
  String get inferenceDetails => 'Technical details';

  @override
  String get cameraNav => 'Camera';

  @override
  String get cameraModePhoto => 'Photo';

  @override
  String get devicesNav => 'Devices';

  @override
  String get deviceTitle => 'ESP32-S3 board';

  @override
  String get deviceIntro =>
      'A small board on a USB port. It reports its state here, and you can switch its LED.';

  @override
  String get deviceIntroCamera =>
      'Whenever the camera detects something, the LED flashes.';

  @override
  String get deviceFailed => 'There is a problem with the board.';

  @override
  String get devicePort => 'Serial port';

  @override
  String get devicePortNone => 'No serial port found';

  @override
  String get devicePortSelect => 'Select a port';

  @override
  String get devicePortRescan => 'Rescan serial ports';

  @override
  String get devicePortHint =>
      'Attach the board with its USB port and rescan. It appears as a serial device from Espressif.';

  @override
  String devicePortCount(int boards, int ports) {
    String _temp0 = intl.Intl.pluralLogic(
      boards,
      locale: localeName,
      other: '$boards Espressif boards',
      one: '1 Espressif board',
      zero: 'No Espressif board',
    );
    String _temp1 = intl.Intl.pluralLogic(
      ports,
      locale: localeName,
      other: '$ports serial ports',
      one: '1 serial port',
    );
    return '$_temp0 on $_temp1';
  }

  @override
  String get deviceConnect => 'Connect';

  @override
  String get deviceDisconnect => 'Disconnect';

  @override
  String get deviceConnected => 'Connected';

  @override
  String get deviceConnecting => 'Connecting…';

  @override
  String get deviceDisconnected => 'Disconnected';

  @override
  String get deviceError => 'Error';

  @override
  String get deviceUptime => 'Uptime';

  @override
  String get deviceFreeHeap => 'Free heap';

  @override
  String get deviceTemperature => 'Chip temperature';

  @override
  String get deviceBootButton => 'BOOT button';

  @override
  String get deviceButtonDown => 'held down';

  @override
  String get deviceButtonUp => 'released';

  @override
  String get deviceDetections => 'Latest detections';

  @override
  String get deviceCamera => 'On-device camera';

  @override
  String get deviceCameraNothing => 'no hits yet';

  @override
  String deviceCameraHits(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hits',
      one: '1 hit',
    );
    return '$_temp0, $percent %';
  }

  @override
  String devicePing(String id) {
    return 'Ping (last id $id)';
  }

  @override
  String get deviceLedNote =>
      'The board shows any colour as on and black as off. A detection flashes the LED for 120 to 300 ms.';

  @override
  String get deviceWebSerialAdd => 'Add a board';

  @override
  String get deviceWebSerialHint =>
      'Add the board: the browser asks which serial port this page may open.';

  @override
  String get cameraResolution => 'Resolution';

  @override
  String get cameraFrameRate => 'Frame rate';

  @override
  String get cameraDetection => 'Detection';

  @override
  String get assistantNav => 'Assistant';

  @override
  String get aiSettings => 'Model and settings';

  @override
  String get aiSourceEndpoint => 'Endpoint';

  @override
  String get aiSourceLocal => 'Local model';

  @override
  String get aiProvider => 'Execution provider';

  @override
  String get aiBaseUrl => 'Base URL (without /v1)';

  @override
  String get aiModel => 'Model';

  @override
  String get aiApiKey => 'API key';

  @override
  String get aiSystemPrompt => 'System prompt';

  @override
  String get aiMaxTokens => 'Maximum new tokens';

  @override
  String get aiTemperature => 'Temperature';

  @override
  String get aiSeed => 'Seed (empty: a fresh answer each time)';

  @override
  String get aiJsonSchema => 'JSON schema for the answer (empty: free text)';

  @override
  String get aiStop => 'Stop strings, one per line';

  @override
  String get aiClear => 'New conversation';

  @override
  String get aiErrorModelLoad =>
      'The model could not be loaded; check the model folder.';

  @override
  String get aiErrorProvider =>
      'The chosen device is not available here; pick CPU.';

  @override
  String get aiErrorEndpoint =>
      'The server did not answer properly; check its address and that it runs.';

  @override
  String get aiErrorTimedOut =>
      'The server took too long to answer; try again, or a shorter question.';

  @override
  String get aiErrorGeneration =>
      'The model stopped with an error while answering.';

  @override
  String get aiErrorInvalid => 'The request was refused; check the settings.';

  @override
  String get aiErrorContextLength =>
      'The conversation is too long for the model; clear it or allow fewer new tokens.';

  @override
  String get aiErrorNoAnswer =>
      'The model gave no answer; ask again or put the question differently.';

  @override
  String get cameraDetectionStart => 'Detect on my camera';

  @override
  String get aiAdvanced => 'Advanced';

  @override
  String get aiTopK => 'Top-k (0 keeps every token)';

  @override
  String get aiBrowserExamples => 'Try one:';

  @override
  String get aiModelsTitle => 'Language models on this device';

  @override
  String get aiModelsNote =>
      'Downloaded from the release OxidANT\'s model lock names and checked by SHA-256 before it is unpacked.';

  @override
  String aiModelSizeUnknown(String name) {
    return '$name: size not known yet';
  }

  @override
  String get aiModelDownload => 'Download';

  @override
  String get aiModelUse => 'Use';

  @override
  String get aiModelInUse => 'In use';

  @override
  String get aiModelCancel => 'Cancel download';

  @override
  String aiModelDownloading(int done, String total) {
    return 'Downloading and checking: $done of $total MB';
  }

  @override
  String get aiModelNone => 'Download a model first';

  @override
  String get aiModelFailedCancelled =>
      'The download was cancelled; nothing was kept.';

  @override
  String get aiAgentNote =>
      'The agent reads the status of the camera, the detection and the board. It asks before every change.';

  @override
  String get aiAgentPrompt => 'Ask the agent';

  @override
  String aiAgentEndpoint(String url, String model) {
    return 'the endpoint $url ($model)';
  }

  @override
  String aiAgentAnsweredBy(String source) {
    return 'Answered by $source';
  }

  @override
  String aiAnswersFrom(String source) {
    return 'Answers come from $source.';
  }

  @override
  String get boardHeading => 'Board';

  @override
  String get statusLedLabel => 'Status LED';

  @override
  String get applyButton => 'Apply';

  @override
  String get pulseButton => 'Pulse 0.5 s';

  @override
  String get offButton => 'Off';

  @override
  String detectionSummary(int count, String objects) {
    return '$count found: $objects';
  }

  @override
  String get detectionNone => 'Nothing found';

  @override
  String get profilingPartPreprocess => 'Prepare the input';

  @override
  String get profilingPartModel => 'Run the model';

  @override
  String get profilingPartPostprocess => 'Decode the output';

  @override
  String get profilingMedian => 'Median';
}
